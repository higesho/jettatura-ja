;;; Jettatura 日本語化: 全角文字の描画
;;; 全角文字の直後には詰め物 U+E000 を置く。等幅の桁計算はそのまま 2 桁になり、
;;; 描画時は全角文字を 2 桁分の幅で描き、詰め物は何も描かない。
(in-package :jjp)

(defconstant +fill+ (code-char #xE000))
(defvar *slots* (make-hash-table))     ; 文字 -> セル番号
(defvar *atlas* nil)                   ; (幅 高さ セル アルファ配列)
(defvar *tex* nil)                     ; GL テクスチャ番号（メインスレッドで初回に作る）
(defparameter *glyph-scale* 0.86)

(defun read-u32 (s)
  (let ((v 0)) (dotimes (i 4 v) (setf v (logior v (ash (read-byte s) (* 8 i)))))))

(defun load-atlas (path)
  (with-open-file (s path :element-type '(unsigned-byte 8))
    (dotimes (i 4) (read-byte s))
    (read-u32 s)
    (let* ((w (read-u32 s)) (h (read-u32 s)) (cell (read-u32 s)) (n (read-u32 s)))
      (clrhash *slots*)
      (dotimes (i n) (setf (gethash (code-char (read-u32 s)) *slots*) i))
      (let ((a (make-array (* w h) :element-type '(unsigned-byte 8))))
        (read-sequence a s)
        (setf *atlas* (list w h cell a) *tex* nil)))))

(defun ensure-texture ()
  (or *tex*
      (destructuring-bind (w h cell a) *atlas*
        (declare (ignore cell) (type (simple-array (unsigned-byte 8) (*)) a))
        (let ((rgba (make-array (* 4 w h) :element-type '(unsigned-byte 8) :initial-element 255))
              (tex (gl:gen-texture)))
          (dotimes (i (* w h)) (setf (aref rgba (+ 3 (* 4 i))) (aref a i)))
          (gl:bind-texture :texture-2d tex)
          (gl:tex-parameter :texture-2d :texture-min-filter :linear-mipmap-linear)
          (gl:tex-parameter :texture-2d :texture-mag-filter :linear)
          (gl:tex-parameter :texture-2d :texture-wrap-s :clamp-to-edge)
          (gl:tex-parameter :texture-2d :texture-wrap-t :clamp-to-edge)
          (gl:tex-image-2d :texture-2d 0 :rgba w h 0 :rgba :unsigned-byte rgba)
          (gl:generate-mipmap :texture-2d)
          (setf *tex* tex)))))

(declaim (inline wide-char-p))
(defun wide-char-p (c)
  "2 桁で描く文字。原文で使われゲームのフォントにある ⏎▶◀❶ は 1 桁のまま"
  (and (>= (char-code c) #x2000) (not (find c "⏎▶◀❶"))))

(defun draw-wide (ch x1 y1 x2 y2)
  "glBegin(QUADS) の途中で呼ばれる。いったん閉じて自前のテクスチャで描き、元に戻す。"
  (let ((slot (gethash ch *slots*)))
    (when (and slot *atlas*)
      (destructuring-bind (w h cell a) *atlas*
        (declare (ignore a))
        (let* ((per (floor w cell))
               (u0 (/ (float (* cell (mod slot per))) w))
               (v0 (/ (float (* cell (floor slot per))) h))
               (u1 (+ u0 (/ (float cell) w)))
               (v1 (+ v0 (/ (float cell) h)))
               (bw (* 2 (- x2 x1))) (bh (- y2 y1))
               (side (* *glyph-scale* (min (abs bw) (abs bh))))
               (cx (+ x1 (/ bw 2))) (cy (+ y1 (/ bh 2)))
               (hx (* (signum bw) (/ side 2))) (hy (* (signum bh) (/ side 2))))
          (gl:end)
          (let ((prev (gl:get-integer :texture-binding-2d)))
            (ensure-texture)
            (gl:bind-texture :texture-2d *tex*)
            (gl:begin :quads)
            (gl:tex-coord u0 v0) (gl:vertex (- cx hx) (- cy hy))
            (gl:tex-coord u1 v0) (gl:vertex (+ cx hx) (- cy hy))
            (gl:tex-coord u1 v1) (gl:vertex (+ cx hx) (+ cy hy))
            (gl:tex-coord u0 v1) (gl:vertex (- cx hx) (+ cy hy))
            (gl:end)
            (gl:bind-texture :texture-2d prev)
            (gl:begin :quads)))))))

(defvar *orig-draw-letter* (fdefinition 'game::draw-letter-2d-*))

(defun draw-letter (sym x1 y1 x2 y2 table lump &rest keys)
  (cond ((not (characterp sym)) (apply *orig-draw-letter* sym x1 y1 x2 y2 table lump keys))
        ((char= sym +fill+) nil)
        ((and (wide-char-p sym) (gethash sym *slots*)) (draw-wide sym x1 y1 x2 y2))
        (t (apply *orig-draw-letter* sym x1 y1 x2 y2 table lump keys))))

(defun install-render ()
  (setf (fdefinition 'game::draw-letter-2d-*) #'draw-letter))
