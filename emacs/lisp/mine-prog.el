;;; mine-prog.el --- LSP, linter e depuração -*- lexical-binding: t; -*-

;;; Commentary:
;; Eglot (LSP), Flymake (linter), Xref, Eldoc e Project já vêm no Emacs.

;;; Code:

(setq display-line-numbers-type 'relative
      display-line-numbers-width-start t)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'hl-line-mode)
(add-hook 'prog-mode-hook #'electric-pair-local-mode)
(add-hook 'prog-mode-hook #'rainbow-delimiters-mode)
(add-hook 'prog-mode-hook
          (lambda () (add-hook 'before-save-hook
                               #'delete-trailing-whitespace nil t)))

(defun mine-prog-eglot ()
  "Liga o LSP se o projeto for confiável; senão, explica como confiar."
  (cond ((not buffer-file-name) nil)
        ((trusted-content-p) (eglot-ensure))
        (t (run-with-idle-timer
            0.5 nil #'message
            "LSP desligado: projeto não confiável. Se for seu, use C-c t"))))

(setq eglot-autoshutdown t
      eglot-extend-to-xref t
      eglot-events-buffer-config '(:size 0 :format full))
(with-eval-after-load 'eglot
  (keymap-set eglot-mode-map "C-c l a" #'eglot-code-actions)
  (keymap-set eglot-mode-map "C-c l r" #'eglot-rename)
  (keymap-set eglot-mode-map "C-c l f" #'eglot-format)
  (keymap-set eglot-mode-map "C-c l i" #'eglot-find-implementation)
  (keymap-set eglot-mode-map "C-c l h" #'eglot-inlay-hints-mode))
(with-eval-after-load 'flymake
  (keymap-set flymake-mode-map "M-n" #'flymake-goto-next-error)
  (keymap-set flymake-mode-map "M-p" #'flymake-goto-prev-error)
  (keymap-set flymake-mode-map "C-c l l" #'flymake-show-buffer-diagnostics))

(setq compilation-scroll-output 'first-error)
(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)
(keymap-global-set "C-c c" #'project-compile)

;; Depurador (LLDB via DAP): M-x dape e escolha lldb-dap; comandos em C-x C-a
(setq dape-buffer-window-arrangement 'right)

(provide 'mine-prog)
;;; mine-prog.el ends here
