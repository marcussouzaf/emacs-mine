;;; mine-clojure.el --- Clojure, trazido da configuração anterior -*- lexical-binding: t; -*-

;;; Commentary:
;; CIDER e clojure-mode continuam vindo do seu perfil Guix padrão.

;;; Code:

(defvar mine-clojure-java-home "/usr/lib/jvm/java-21-openjdk-amd64"
  "O Java 25 do Guix quebra o orchard/cider-nrepl.")

(when (file-executable-p (expand-file-name "bin/java" mine-clojure-java-home))
  (setenv "LEIN_JAVA_CMD" (expand-file-name "bin/java" mine-clojure-java-home))
  (setenv "JAVA_HOME" mine-clojure-java-home))

(dolist (hook '(clojure-mode-hook cider-repl-mode-hook))
  (add-hook hook #'enable-paredit-mode)
  (add-hook hook #'rainbow-delimiters-mode))

(with-eval-after-load 'clojure-mode
  (define-clojure-indent
   (defroutes 'defun)
   (GET 2) (POST 2) (PUT 2) (DELETE 2) (HEAD 2) (ANY 2)
   (context 'defun)))

(setq cider-repl-pop-to-buffer-on-connect 'display-only
      cider-repl-history-file (locate-user-emacs-file ".cider-history")
      cider-repl-history-size 1000
      cider-repl-use-pretty-printing t
      cider-show-error-buffer 'only-in-repl)

(provide 'mine-clojure)
;;; mine-clojure.el ends here
