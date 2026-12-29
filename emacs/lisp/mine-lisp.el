;;; mine-lisp.el --- Common Lisp, Emacs Lisp e Scheme -*- lexical-binding: t; -*-

;;; Code:

;; M-x sly abre o REPL. Erros e avisos do compilador do SBCL aparecem
;; sublinhados com C-c C-k (arquivo) ou C-c C-c (forma atual).
(setq inferior-lisp-program "sbcl"
      sly-net-coding-system 'utf-8-unix)
(with-eval-after-load 'sly
  ;; Usa o Corfu, como nas outras linguagens.
  (sly-symbol-completion-mode -1))
(with-eval-after-load 'sly-mrepl
  (setq sly-mrepl-history-file-name
        (locate-user-emacs-file "var/sly-mrepl-history"))
  ;; Ao sair, o Emacs tentaria anotar o fim do processo num trecho que o SLY
  ;; já marcou como somente leitura, e daria erro. Dispensa a anotação.
  (advice-add 'sly-mrepl--teardown :before
              (lambda (&rest _)
                (when-let* ((proc (get-buffer-process (current-buffer))))
                  (set-process-sentinel proc #'ignore)))
              '((name . mine-lisp-quiet-teardown))))

(dolist (hook '(lisp-mode-hook emacs-lisp-mode-hook scheme-mode-hook
                lisp-data-mode-hook))
  (add-hook hook #'enable-paredit-mode)
  ;; O Paredit já equilibra os pares.
  (add-hook hook (lambda () (electric-pair-local-mode -1)) 90))
(with-eval-after-load 'paredit
  ;; Devolve M-s (buscas) e M-? (referências) aos comandos padrão do Emacs.
  (keymap-set paredit-mode-map "M-s" nil)
  (keymap-set paredit-mode-map "M-?" nil)
  (keymap-set paredit-mode-map "C-c s" #'paredit-splice-sexp))

(setq geiser-active-implementations '(guile))

(defun my-eval-and-run-all-tests-in-buffer ()
  "Apaga os testes ERT carregados, avalia o buffer e roda todos."
  (interactive)
  (require 'ert)
  (ert-delete-all-tests)
  (eval-buffer)
  (ert t))

(provide 'mine-lisp)
;;; mine-lisp.el ends here
