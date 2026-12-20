;;; Jettatura 日本語化: 訳文の当てはめ
;;; text.tsv（英文 TAB 訳文、\n などはエスケープ）を読み、
;;;  1) コードの定数文字列とコンパイル済み書式 fmt$...
;;;  2) GAME / DEV パッケージの大域変数から辿れるデータ
;;; の英文を訳文に置き換える。ゲームが比較する文字列（入力の答え・呪文の短い名前・
;;; ハッシュ表のキーなど）は置き換えない。セーブの直前には英文に戻し、終わったら訳文に戻す。
(in-package :jjp)

(defvar *tr* (make-hash-table :test 'equal))     ; 英文 -> 訳文（詰め物入り）
(defvar *trf* (make-hash-table :test 'equal))    ; "fmt$英文" -> 訳文
(defvar *rev* (make-hash-table :test 'equal))    ; 訳文 -> 英文（セーブ用）
(defvar *never* (make-hash-table :test 'eq))     ; 置き換えない文字列オブジェクト
(defvar *subst* nil)                             ; 部分置換 ((英文 . 訳文) ...)
(defvar *scoped* (make-hash-table :test 'equal)) ; 英文 -> ((関数名 . 訳文) ...)  関数ごとに訳し分ける分
(defvar *fsubs* (make-hash-table :test 'equal))  ; 関数名 -> ((英単語 . 訳) ...)  その関数の戻り値の中の語を置き換える
(defvar *log* nil)

(defun jlog (fmt &rest args)
  (when *log*
    (with-open-file (o *log* :direction :output :if-exists :append :if-does-not-exist :create
                             :external-format :utf-8)
      (apply #'format o fmt args) (terpri o))))

;;; ---------------------------------------------------------------- 表の読み込み
(defun unesc (s)
  (with-output-to-string (o)
    (loop with i = 0 while (< i (length s)) do
      (let ((c (char s i)))
        (if (and (char= c #\\) (< (1+ i) (length s)))
            (let ((d (char s (1+ i))))
              (write-char (case d (#\n #\Newline) (#\t #\Tab) (#\r #\Return) (t d)) o)
              (incf i 2))
            (progn (write-char c o) (incf i)))))))

(defun widen (s)
  "全角文字の後ろに詰め物を入れる（既に入っていれば入れない）"
  (with-output-to-string (o)
    (loop for i below (length s) for c = (char s i) do
      (write-char c o)
      (when (and (wide-char-p c) (char/= c +fill+)
                 (not (and (< (1+ i) (length s)) (char= (char s (1+ i)) +fill+))))
        (write-char +fill+ o)))))

(defun load-table (path)
  (clrhash *tr*) (clrhash *trf*) (clrhash *rev*) (clrhash *scoped*) (clrhash *fsubs*) (setf *subst* nil)
  (with-open-file (s path :external-format :utf-8)
    (loop for line = (read-line s nil) while line do
      (let ((line (string-right-trim '(#\Return) line)))
        (when (and (plusp (length line)) (char/= (char line 0) #\#))
          (let ((tab (position #\Tab line)))
            (when tab
              (let* ((en (unesc (subseq line 0 tab)))
                     (rest (subseq line (1+ tab)))
                     (tab2 (position #\Tab rest))
                     (jp0 (if tab2 (subseq rest 0 tab2) rest))
                     (jp (cond ((string= jp0 "{}") "")                     ; {} = 空の訳
                               ((string= jp0 "{=}") "=")                   ; {=} = 英語のまま（関数ごと指定で使う）
                               (t (widen (unesc jp0)))))
                     (flag (and tab2 (subseq rest (1+ tab2)))))
                (cond ((and (zerop (length jp)) (string/= jp0 "{}")))
                      ((equal flag "sub") (push (cons en jp) *subst*))
                      ((and flag (> (length flag) 5) (string= "fsub:" flag :end2 5))
                       (push (cons en jp) (gethash (subseq flag 5) *fsubs*)))
                      ;; fsub0: 桁合わせをしない（右寄せの数字が続く所など）
                      ((and flag (> (length flag) 6) (string= "fsub0:" flag :end2 6))
                       (push (list en jp) (gethash (subseq flag 6) *fsubs*)))
                      ;; §関数名§英文 : その関数のコードの定数だけ
                      ((and (> (length en) 2) (char= (char en 0) #\SECTION_SIGN))
                       (let ((p (position #\SECTION_SIGN en :start 1)))
                         (push (cons (subseq en 1 p) (if (string= jp0 "{=}") (subseq en (1+ p)) jp))
                               (gethash (subseq en (1+ p)) *scoped*))))
                      (t (setf (gethash en *tr*) jp
                               (gethash (concatenate 'string "fmt$" en) *trf*) jp)
                         (unless (gethash jp *rev*) (setf (gethash jp *rev*) en)))))))))))
  (setf *subst* (sort *subst* #'> :key (lambda (e) (length (car e)))))
  (hash-table-count *tr*))

(defun tr (s)
  (and (stringp s) (not (gethash s *never*)) (gethash s *tr*)))

(defun subst-all (s)
  "表に丸ごとあれば訳文、なければ部分置換を当てる"
  (or (tr s)
      (let ((r s))
        (dolist (e *subst* r)
          (let ((p (search (car e) r)))
            (loop while p do
              (setf r (concatenate 'string (subseq r 0 p) (cdr e) (subseq r (+ p (length (car e))))))
              (setf p (search (car e) r :start2 (+ p (length (cdr e)))))))))))

;;; ---------------------------------------------------------------- 置き換えない文字列
(defun mark-never (x &optional (depth 0))
  (when (< depth 10)
    (typecase x
      (string (setf (gethash x *never*) t))
      (cons (loop for tail = x then (cdr tail) while (consp tail)
                  do (mark-never (car tail) (1+ depth)))))))

(defun collect-never ()
  (clrhash *never*)
  ;; 入力式の答え (PROMPT-TEXT-INPUT "問い" (:LABEL ("答え" ...) ...))
  (let ((seen (make-hash-table :test 'eq)))
    (labels ((scan (x d)
               (when (and (consp x) (< d 40) (not (gethash x seen)))
                 (setf (gethash x seen) t)
                 (when (and (symbolp (car x)) (string= (symbol-name (car x)) "PROMPT-TEXT-INPUT"))
                   (loop for e in (cddr x) do (mark-never e)))
                 (loop for tail = x then (cdr tail) while (consp tail) do (scan (car tail) (1+ d))))))
      (when (boundp 'game::*incident-registry*)
        (let ((reg (symbol-value 'game::*incident-registry*)))
          (if (hash-table-p reg)
              (maphash (lambda (k v) (declare (ignore k)) (scan v 0)) reg)
              (scan reg 0)))))))

;;; ---------------------------------------------------------------- 1) コードの定数
(defun fmt-fn-name (c)
  (when (functionp c)
    (let ((n (ignore-errors (sb-kernel:%fun-name c))))
      (and (stringp n) (> (length n) 4) (string= "fmt$" n :end2 4) n))))

(defun make-fmt (jp)
  (lambda (stream &rest args) (apply #'format stream jp args) nil))

(defvar *fmt-cache* (make-hash-table :test 'equal))

(defun code-fun-names (obj)
  (loop for i below (sb-kernel:code-n-entries obj)
        for n = (ignore-errors (sb-kernel:%simple-fun-name (sb-kernel:%code-entry-point obj i)))
        collect (if (symbolp n) (symbol-name n) (princ-to-string n))))

(defun patch-code ()
  (let ((todo nil) (n 0) (consts nil))
    (sb-vm:map-allocated-objects
     (lambda (obj type size) (declare (ignore size))
       (when (= type sb-vm:code-header-widetag)
         (loop for i from sb-vm:code-constants-offset below (sb-kernel:code-header-words obj)
               for c = (sb-kernel:code-header-ref obj i)
               do (cond ((stringp c)
                         (when (and (not (gethash c *never*)) (or (gethash c *tr*) (gethash c *scoped*)))
                           (push (list obj i c) todo)))
                        ((functionp c)
                         (let ((nm (fmt-fn-name c)))
                           (when (and nm (or (gethash nm *trf*) (gethash (subseq nm 4) *scoped*)))
                             (push (list obj i (cons :fmt nm)) todo))))
                        ((or (consp c) (simple-vector-p c)) (push (cons c obj) consts))))))
     :all)
    (dolist (e todo)
      (destructuring-bind (obj i c) e
        (let ((v (if (consp c)
                     (let* ((sc (gethash (subseq (cdr c) 4) *scoped*))
                            (jp (or (and sc (let ((names (code-fun-names obj)))
                                              (cdr (find-if (lambda (e) (member (car e) names :test #'string=)) sc))))
                                    (gethash (cdr c) *trf*))))
                       (and jp (or (gethash jp *fmt-cache*) (setf (gethash jp *fmt-cache*) (make-fmt jp)))))
                     (let ((sc (gethash c *scoped*)))
                       (or (and sc (let ((names (code-fun-names obj)))
                                     (cdr (find-if (lambda (e) (member (car e) names :test #'string=)) sc))))
                           (gethash c *tr*))))))
          (when v
            (setf (sb-kernel:code-header-ref obj i) v)
            (incf n)))))
    (let ((m 0) (seen (make-hash-table :test 'eq)))
      (dolist (e consts)
        (let ((names nil))
          (incf m (rewrite (car e)
                           (lambda (str)
                             (let ((sc (gethash str *scoped*)))
                               (or (and sc (not (gethash str *never*))
                                        (cdr (find-if (lambda (x) (member (car x) (or names (setf names (code-fun-names (cdr e))))
                                                                          :test #'string=))
                                                      sc)))
                                   (tr str))))
                           seen 0))))
      (jlog "patch-code: ~d constants, ~d in constant data" n m)
      (+ n m))))

;;; 書式から呼ぶ補助  ~/jjp::de/ : 空でなければ「〜で」
(defun de (stream arg &rest r)
  (declare (ignore r))
  (when (and (stringp arg) (plusp (length (string-trim " " arg))))
    (write-string arg stream) (write-string (widen "で") stream)))


;; 戦闘の 1 行目「X は」で動詞と武器を預かり、2 行目「Y に 武器で 動詞」で出す
;; 英語は 1 行目「X verb weapon」、2 行目「Y」
(defvar *stash* nil)
(defun st (stream arg &rest r)
  (declare (ignore stream r))
  (setf *stash* (append (if (>= (length *stash*) 4) nil *stash*) (list arg))))
(defun tgt (stream arg &rest r)
  (declare (ignore r))
  (when (stringp arg) (write-string arg stream))
  (write-string (widen "に") stream)
  (when (= (length *stash*) 4)
    (destructuring-bind (cv verb cw weapon) *stash*
      (write-string " " stream)
      (when (and (stringp weapon) (plusp (length (string-trim " " weapon))))
        (format stream "~a~a~a" cw weapon (widen "で")))
      (format stream "~a~a" cv verb)))
  (setf *stash* nil))

;;; ---------------------------------------------------------------- 2) データ
(defparameter *skip-vars*
  '("*SOURCE-FILES*" "*GAME-FONT-REGISTRY*" "*TEXTURE-REGISTRY*" "*FRAGMENT-SHADER-SOURCE-VBO*"
    "*FRAGMENT-SHADER-SOURCE-DL*" "*VERTEX-SHADER-SOURCE-VBO*" "*VERTEX-SHADER-SOURCE-DL*" "*WINDOW-DEBUG-TEXT*"
    "*MAINFONT*" "*JP-JOYO-KANJI*" "*JP-KATAKANA*" "*JP-HIRAGANA*" "*JP-MARKS*" "*UNI-MARKS*" "*EN-CHARS*" "*ASCII*"
    "*SAVEGAME-FILENAME*" "*BUILD-TIME-STRING*" "*EDITMODE-INFO-WINDOW-NAME*" "*EDIT-MODE-MENU-HELP-TEXT*"
    "*MONSTER-PRINT-FORMAT-STRING*" "*WINDOW-PRINT-FORMAT-STRING*" "*HERO-PRINT-FORMAT-STRING*" "*ENCTABLES*"
    "*NEW-HERO-AGE-DICE*" "*NEW-HERO-GOLD-DICE*" "*CAMPAIGN-TOWER-NAME*" "*BUGREPORT-EMAIL-ADDRESS*" "*ENJP*" "*LOREM-IPSUM*"))

(defparameter *skip-slots*
  '(("DUNGEON" . "FLOORNAME") ("DUNGEON" . "TILESET") ("DUNGEON" . "DEVNOTES") ("MONATTACK" . "DAMAGEROLLS")
    ("SPELL" . "INTENSITY") ("SPELL" . "NAME") ("THEATRICAL-PAGED-TEXT" . "TEXT-TO-PRINT")))

(defparameter *skip-types*
  '("DEFSTRUCT-DESCRIPTION" "DEFINITION-SOURCE-LOCATION" "CONDITION-CLASSOID" "BUILT-IN-CLASSOID"
    "STRUCTURE-CLASSOID" "DEFSTRUCT-SLOT-DESCRIPTION" "PACKAGE" "MUTEX" "TEXTURE-INFO" "BITMAP-FONT"
    "FLOOR-ENCOUNTER-INFO" "ELEVATORDEF" "TRIGGER" "WIDGET" "USER-SCREEN"))

(defun skip-slot-p (type slot)
  (let ((tn (symbol-name type)) (sn (symbol-name slot)))
    (find-if (lambda (e) (and (string= (car e) tn) (string= (cdr e) sn))) *skip-slots*)))

(defun rewrite (x fn seen depth)
  "X の中の文字列を (funcall FN 文字列) が返す文字列に置き換える。置き換えた数を返す。"
  (let ((n 0))
    (labels ((sub (v) (and (stringp v) (funcall fn v)))
             (walk (x depth)
               (when (or (> depth 14) (not x)) (return-from walk))
               (typecase x
                 ((or string symbol number character function sb-sys:system-area-pointer) nil)
                 (t (when (gethash x seen) (return-from walk))
                    (setf (gethash x seen) t)
                    (typecase x
                      (cons
                       (loop for tail = x then (cdr tail) for i from 0
                             while (and (consp tail) (< i 100000))
                             do (let ((r (sub (car tail))))
                                  (if r (progn (setf (car tail) r) (incf n)) (walk (car tail) (1+ depth))))
                                (unless (listp (cdr tail))
                                  (let ((r (sub (cdr tail))))
                                    (if r (progn (setf (cdr tail) r) (incf n)) (walk (cdr tail) (1+ depth)))))))
                      (simple-vector
                       (loop for i below (length x)
                             do (let ((r (sub (svref x i))))
                                  (if r (progn (setf (svref x i) r) (incf n)) (walk (svref x i) (1+ depth))))))
                      ((and vector (not simple-array))
                       (when (eq (array-element-type x) t)
                         (loop for i below (length x)
                               do (let ((r (sub (aref x i))))
                                    (if r (progn (setf (aref x i) r) (incf n)) (walk (aref x i) (1+ depth)))))))
                      ((and array (not vector))
                       (when (eq (array-element-type x) t)
                         (loop for i below (array-total-size x)
                               do (let ((r (sub (row-major-aref x i))))
                                    (if r (progn (setf (row-major-aref x i) r) (incf n))
                                        (walk (row-major-aref x i) (1+ depth)))))))
                      (hash-table
                       ;; キーはそのまま、値だけ置き換える
                       (let ((ch nil))
                         (maphash (lambda (k v)
                                    (let ((r (sub v)))
                                      (if r (push (cons k r) ch) (walk v (1+ depth))))
                                    (unless (stringp k) (walk k (1+ depth))))
                                  x)
                         (dolist (c ch) (setf (gethash (car c) x) (cdr c)) (incf n))))
                      (structure-object
                       (let* ((type (type-of x))
                              (dd (and (symbolp type) (not (member (symbol-name type) *skip-types* :test #'string=))
                                       (sb-kernel:find-defstruct-description type nil))))
                         (when dd
                           (dolist (dsd (sb-kernel:dd-slots dd))
                             (when (and (eq (sb-kernel:dsd-raw-type dsd) t)
                                        (not (skip-slot-p type (sb-kernel:dsd-name dsd))))
                               (let* ((idx (sb-kernel:dsd-index dsd))
                                      (v (sb-kernel:%instance-ref x idx))
                                      (r (sub v)))
                                 (if r (progn (setf (sb-kernel:%instance-ref x idx) r) (incf n))
                                     (walk v (1+ depth)))))))))
                      (standard-object
                       (ignore-errors
                        (dolist (sd (sb-mop:class-slots (class-of x)))
                          (let ((nm (sb-mop:slot-definition-name sd)))
                            (when (slot-boundp x nm)
                              (let* ((v (slot-value x nm)) (r (sub v)))
                                (if r (progn (setf (slot-value x nm) r) (incf n)) (walk v (1+ depth))))))))))))))
      (walk x depth))
    n))

(defun patch-vars (&optional (fn #'tr))
  (let ((n 0) (seen (make-hash-table :test 'eq)))
    (dolist (p '(:game :dev))
      (when (find-package p)
        (do-symbols (s p)
          (when (and (eq (symbol-package s) (find-package p)) (boundp s)
                     (not (constantp s))
                     (not (member (symbol-name s) *skip-vars* :test #'string=)))
            (let* ((v (symbol-value s)) (r (and (stringp v) (funcall fn v))))
              (if r (progn (setf (symbol-value s) r) (incf n))
                  (incf n (rewrite v fn seen 0))))))))
    (jlog "patch-vars: ~d" n)
    n))

;;; ---------------------------------------------------------------- 3) 実行時の差し込み
(defun wrap (name maker)
  "関数 NAME を (funcall MAKER 元の関数) で置き換える（二重には包まない）"
  (let ((sym (find-symbol name "GAME")))
    (when (and sym (fboundp sym) (not (get sym 'jjp-orig)))
      (let ((orig (fdefinition sym)))
        (setf (get sym 'jjp-orig) orig)
        (setf (fdefinition sym) (funcall maker orig))))))

(defun rev (s) (and (stringp s) (gethash s *rev*)))

(defun word-char-p (c) (or (alpha-char-p c) (char= c #\-) (char= c #\_)))

(defun replace-words (s pairs)
  "S の中の語（前後が英数字でない）を PAIRS (英 . 訳) で置き換える"
  (dolist (e pairs s)
    (let ((p 0))
      (loop for i = (search (car e) s :start2 p) while i do
        (let ((j (+ i (length (car e)))))
          (if (and (or (zerop i) (not (word-char-p (char (car e) 0))) (not (word-char-p (char s (1- i)))))
                   (or (>= j (length s)) (not (word-char-p (char (car e) (1- (length (car e))))))
                       (not (word-char-p (char s j)))))
              ;; 桁をそろえる: 訳が狭ければ空白を足し、広ければ後ろの空白を食う（1 つは残す）
              (let* ((to (if (consp (cdr e)) (cadr e) (cdr e)))
                     (diff (if (consp (cdr e)) 0 (- (cells (car e)) (cells to))))
                     (nsp (loop for k from j below (length s) while (char= (char s k) #\Space) count t))
                     (eat (if (< diff 0) (min (- diff) (max 0 (1- nsp))) 0))
                     (new (if (> diff 0)
                              (concatenate 'string to (make-string diff :initial-element #\Space))
                              to)))
                (setf s (concatenate 'string (subseq s 0 i) new (subseq s (+ j eat)))
                      p (+ i (length new))))
              (setf p j)))))))

(defun cells (str)
  "表示の桁数（色コードは 0、ほかは 1。全角は字と埋め草 U+E000 で 2）"
  (let ((n 0) (i 0) (len (length str)))
    (loop while (< i len) do
      (let ((c (char str i)))
        (cond ((and (char= c #\^) (< (1+ i) len) (digit-char-p (char str (1+ i))))
               (incf i (if (and (< (+ i 2) len) (digit-char-p (char str (+ i 2)))) 3 2)))
              (t (incf n) (incf i)))))
    n))

(defmacro safe (fallback &body body)
  "フックの中の誤りでゲームを止めない: 失敗したら FALLBACK を返す"
  `(handler-case (progn ,@body) (error (e) (jlog "hook error: ~a" e) ,fallback)))

(defun same-buf (orig new)
  "ORIG が詰め直しのきく文字列（フィルポインタ付き）なら NEW の中身を ORIG に書き戻して ORIG を返す。
   ゲームは戻り値の型（単純配列でない文字列）を当てにしていることがある"
  (cond ((eq orig new) orig)
        ((and (array-has-fill-pointer-p orig)
              (or (adjustable-array-p orig) (<= (length new) (array-dimension orig 0))))
         (setf (fill-pointer orig) 0)
         (loop for c across new do (vector-push-extend c orig))
         orig)
        ((array-has-fill-pointer-p orig) orig)          ; 入りきらないなら英語のまま
        (t new)))

(defun sub-arg (v) (if (stringp v) (safe v (same-buf v (subst-all v))) v))

(defun sub-keys (keys names)
  "キーワード引数の並び KEYS のうち NAMES の値を訳す"
  (loop for (k v) on keys by #'cddr
        collect k collect (if (member k names) (sub-arg v) v)))

(defun install-hooks ()
  ;; 文字列が画面に渡るところ: 丸ごと訳 + 部分置換（機械語に 1 文字ずつ埋め込まれた文字列の分）
  (wrap "SET-WINDOW-TEXT"
        (lambda (orig) (lambda (window text &rest keys)
                         (apply orig window (sub-arg text) keys))))
  (maphash (lambda (fname pairs)
             (let ((pairs (sort (copy-list pairs) #'> :key (lambda (e) (length (car e))))))
               (wrap fname (lambda (orig)
                             (lambda (&rest args)
                               (let ((r (multiple-value-list (apply orig args))))
                                 (when (stringp (car r))
                                   (let ((o (car r)))
                                     (setf (car r) (safe o (same-buf o (replace-words o pairs))))))
                                 (values-list r)))))))
           *fsubs*)
  ;; 戻り値の文字列に部分置換をかける関数（機械語に埋め込まれた語を返すもの）
  (dolist (fname '("GEN-CHOICES-TEXT"))
    (wrap fname (lambda (orig)
                  (lambda (&rest args)
                    (let ((r (multiple-value-list (apply orig args))))
                      (when (stringp (car r))
                        (let ((o (car r)))
                          (setf (car r) (safe o (same-buf o (subst-all o))))))
                      (values-list r))))))
  (wrap "SET-WINDOW-HEADER"
        (lambda (orig) (lambda (window text &rest keys)
                         (apply orig window (sub-arg text) keys))))
  (wrap "POPUP"
        (lambda (orig) (lambda (text &rest keys)
                         (apply orig (sub-arg text) (sub-keys keys '(:header))))))
  (dolist (e '(("CREATE-RESPONSE-WINDOW" :text :header) ("CREATE-TEXT-WIDGET" :text)
               ("MAKE-THEATRICAL-PAGED-TEXT" :text-to-print) ("CREATE-THING-LIST-WINDOW" :header)))
    (let ((names (cdr e)))
      (wrap (car e)
            (lambda (orig)
              (if (string= (car e) "CREATE-THING-LIST-WINDOW")
                  (lambda (things &rest keys) (apply orig things (sub-keys keys names)))
                  (lambda (&rest keys) (apply orig (sub-keys keys names))))))))
  ;; セーブ: 英文に戻して保存し、訳文に戻す。ロード: 読んだデータを訳す
  (wrap "SAVE-GAMESTATE"
        (lambda (orig) (lambda (&rest args)
                         (let ((gs (or (getf args :gamestate) (symbol-value 'game::*gamestate*))))
                           (rewrite gs #'rev (make-hash-table :test 'eq) 0)
                           (unwind-protect (apply orig args)
                             (rewrite gs #'tr (make-hash-table :test 'eq) 0))))))
  (wrap "LOAD-GAMESTATE"
        (lambda (orig) (lambda (&rest args)
                         (let ((r (multiple-value-list (apply orig args))))
                           (ignore-errors (rewrite (car r) #'tr (make-hash-table :test 'eq) 0))
                           (ignore-errors (patch-vars))
                           (values-list r))))))
