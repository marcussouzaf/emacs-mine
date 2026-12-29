;;; mine-base.el --- Padrões do próprio Emacs -*- lexical-binding: t; -*-

;;; Code:

;; Arquivos auxiliares fora dos projetos.
(let ((backups (locate-user-emacs-file "var/backup/"))
      (autosaves (locate-user-emacs-file "var/auto-save/")))
  (make-directory backups t)
  (make-directory autosaves t)
  (setq backup-directory-alist `(("." . ,backups))
        auto-save-file-name-transforms `((".*" ,autosaves t))))
(setq backup-by-copying t
      version-control t
      delete-old-versions t
      create-lockfiles nil)

(setq-default indent-tabs-mode nil
              tab-width 4
              fill-column 80)
(setq use-short-answers t
      ring-bell-function #'ignore
      sentence-end-double-space nil
      enable-recursive-minibuffers t
      read-process-output-max (* 1024 1024) ; respostas grandes do LSP
      help-window-select t)

(savehist-mode 1)
(recentf-mode 1)
(save-place-mode 1)
(global-auto-revert-mode 1)
(delete-selection-mode 1)
(repeat-mode 1)                         ; C-x o o o, C-x } } }
(winner-mode 1)                         ; C-c <left> desfaz layout de janelas
(minibuffer-depth-indicate-mode 1)

;; Digite um prefixo (C-x, C-c, C-h) e espere: aparecem as opções.
(setq which-key-idle-delay 0.6)
(which-key-mode 1)

(setq ibuffer-expert t
      ibuffer-saved-filter-groups
      '(("default"
         ("Lisp/Scheme" (or (derived-mode . lisp-data-mode)
                            (mode . scheme-mode) (mode . sly-mrepl-mode)))
         ("C/C++" (or (derived-mode . c-ts-base-mode) (mode . c-mode)
                      (mode . c++-mode)))
         ("Zig" (mode . zig-mode))
         ("Verilog" (mode . verilog-mode))
         ("Clojure" (or (derived-mode . clojure-mode)
                        (mode . cider-repl-mode)))
         ("Magit" (name . "^magit"))
         ("Arquivos" (mode . dired-mode))
         ("Documentação" (or (mode . help-mode) (mode . Info-mode))))))
(add-hook 'ibuffer-mode-hook
          (lambda () (ibuffer-switch-to-saved-filter-groups "default")))
(keymap-global-set "C-x C-b" #'ibuffer)
(keymap-global-set "C-x u" #'vundo)     ; árvore de undo; C-/ segue normal
(keymap-global-set "M-o" #'other-window)

(provide 'mine-base)
;;; mine-base.el ends here
