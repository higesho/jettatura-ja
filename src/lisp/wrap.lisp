;;; Jettatura 日本語化: 折り返し
;;; 元の AUTO-WORD-WRAP は空白でしか切らない。日本語は全角文字ごとに切れるようにする。
;;; 全角文字と詰め物は必ず一組で扱う。色指定 ^NN は幅に数えない。行頭禁則あり。
(in-package :jjp)

(defparameter *no-start* "、。，．・：；？！ー…）」』】〕＞〉》ゃゅょっぁぃぅぇぉャュョッァィゥェォ")

(defun color-code-len (s i)
  "S の I 文字目から始まる色指定 ^NN の長さ（なければ 0）"
  (if (and (char= (char s i) #\^) (< (1+ i) (length s)) (digit-char-p (char s (1+ i))))
      (if (and (< (+ i 2) (length s)) (digit-char-p (char s (+ i 2)))) 3 2)
      0))

(defun tokens (line)
  "行を (文字列 . 幅) の並びに分ける。空白は幅 1 の独立した要素。"
  (let ((out nil) (i 0) (n (length line)))
    (loop while (< i n) do
      (let ((c (char line i)) (cl (color-code-len line i)))
        (cond ((plusp cl) (push (cons (subseq line i (+ i cl)) 0) out) (incf i cl))
              ((char= c #\Space) (push (cons " " 1) out) (incf i))
              ((wide-char-p c)
               (let ((j (if (and (< (1+ i) n) (char= (char line (1+ i)) +fill+)) (+ i 2) (1+ i))))
                 (push (cons (subseq line i j) (- j i)) out) (setf i j)))
              (t (let ((j i))
                   (loop while (and (< j n) (char/= (char line j) #\Space) (not (wide-char-p (char line j)))
                                    (zerop (color-code-len line j)))
                         do (incf j))
                   (push (cons (subseq line i j) (- j i)) out) (setf i j))))))
    ;; 行頭禁則の文字と閉じ括弧・句読点は前の要素にくっつける。色指定は次の要素にくっつける
    (let ((merged nil))
      (dolist (tk (nreverse out))
        (cond ((and merged (plusp (length (car tk))) (find (char (car tk) 0) *no-start*)
                    (string/= (car (first merged)) " "))
               (setf (first merged) (cons (concatenate 'string (car (first merged)) (car tk))
                                          (+ (cdr (first merged)) (cdr tk)))))
              ((and merged (zerop (cdr (first merged))) (string/= (car tk) " "))
               (setf (first merged) (cons (concatenate 'string (car (first merged)) (car tk)) (cdr tk))))
              (t (push tk merged))))
      (nreverse merged))))

(defun wrap-line (line width out)
  (let ((col 0) (cur (make-string-output-stream)) (pending-space nil) (first t))
    (flet ((newline ()
             (unless first (write-char #\Newline out))
             (write-string (get-output-stream-string cur) out)
             (setf first nil col 0 pending-space nil)))
      (dolist (tk (tokens line))
        (if (string= (car tk) " ")
            (setf pending-space (if (zerop col) nil t))
            (let ((w (cdr tk)) (sp (if pending-space 1 0)))
              (when (and (plusp col) (> (+ col sp w) width))
                (newline) (setf sp 0))
              (when (plusp sp) (write-char #\Space cur))
              (write-string (car tk) cur)
              (incf col (+ sp w))
              (setf pending-space nil))))
      (newline))))

(defun jp-word-wrap (str width)
  (with-output-to-string (out)
    (let ((lines (loop with start = 0 for p = (position #\Newline str :start start)
                       collect (string-right-trim '(#\Return) (subseq str start p))
                       while p do (setf start (1+ p)))))
      (loop for (line . more) on lines do
        (wrap-line line width out)
        (when more (write-char #\Newline out))))))

(defun has-wide-p (s) (and (stringp s) (find-if #'wide-char-p s)))

(defun install-wrap ()
  ;; 日本語を含むときだけ自前の折り返しを使い、英語だけの文は元のまま
  (wrap "AUTO-WORD-WRAP"
        (lambda (orig) (lambda (str width)
                         (if (has-wide-p str) (jp-word-wrap str width) (funcall orig str width))))))
