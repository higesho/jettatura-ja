;;; Jettatura 日本語化パッチ 起動ファイル
;;; winmm.dll がゲームの起動直後にこのファイルを読み込む。
;;; jettatura_jp フォルダを消せば（または winmm.dll を消せば）英語に戻る。
(defpackage :jjp (:use :cl))
(in-package :jjp)

(defvar *dir* (directory-namestring *load-truename*))
(defun path (name) (concatenate 'string *dir* name))

(handler-case
    (progn
      (load (path "render.lisp") :external-format :utf-8)
      (load (path "apply.lisp") :external-format :utf-8)
      (load (path "wrap.lisp") :external-format :utf-8)
      (setf *log* (path "jp.log"))
      (with-open-file (o *log* :direction :output :if-exists :supersede :if-does-not-exist :create)
        (format o "Jettatura JP boot~%"))
      (load-atlas (path "font.bin"))
      (install-render)
      (jlog "table: ~d" (load-table (path "text.tsv")))
      (collect-never)
      (patch-code)
      (patch-vars)
      (install-wrap)
      (install-hooks)
      (jlog "ready"))
  (error (e)
    (ignore-errors
     (with-open-file (o (path "jp.log") :direction :output :if-exists :append :if-does-not-exist :create)
       (format o "ERROR: ~a~%" e)))))
