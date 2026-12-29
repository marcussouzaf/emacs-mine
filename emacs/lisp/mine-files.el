;;; mine-files.el --- Dired, árvore de arquivos, Git e terminal -*- lexical-binding: t; -*-

;;; Code:

(setq dired-listing-switches "-alhv --group-directories-first"
      dired-dwim-target t               ; copia/move para o outro Dired aberto
      dired-kill-when-opening-new-dired-buffer t
      dired-recursive-copies 'always
      delete-by-moving-to-trash t)
(add-hook 'dired-mode-hook #'dired-hide-details-mode) ; "(" mostra detalhes
(add-hook 'dired-mode-hook #'hl-line-mode)
(add-hook 'dired-mode-hook #'nerd-icons-dired-mode)

;; A árvore É um buffer Dired: tudo que você aprende num vale no outro.
(setq dired-sidebar-theme 'none         ; ícones vêm do nerd-icons-dired
      dired-sidebar-width 32
      dired-sidebar-use-custom-font nil
      dired-sidebar-should-follow-file t)
(keymap-global-set "<f8>" #'dired-sidebar-toggle-sidebar)
(keymap-global-set "C-c d" #'dired-sidebar-toggle-sidebar)

;; Git
(keymap-global-set "C-x g" #'magit-status)
(global-diff-hl-mode 1)
(add-hook 'magit-post-refresh-hook #'diff-hl-magit-post-refresh)
(unless (display-graphic-p) (diff-hl-margin-mode 1))

;; Terminal em Emacs Lisp puro. O vterm saiu por depender da libvterm 0.3.3
;; (CVE-2026-155334).
(setq eat-term-scrollback-size (* 1024 1024)
      eat-kill-buffer-on-exit t)
(keymap-global-set "C-c v" #'eat)

(provide 'mine-files)
;;; mine-files.el ends here
