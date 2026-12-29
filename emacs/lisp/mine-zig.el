;;; mine-zig.el --- Zig com zls -*- lexical-binding: t; -*-

;;; Code:

(add-to-list 'auto-mode-alist '("\\.\\(?:zig\\|zon\\)\\'" . zig-mode))
(setq zig-format-on-save t)             ; zig fmt, o estilo oficial
(add-hook 'zig-mode-hook #'mine-prog-eglot)

(provide 'mine-zig)
;;; mine-zig.el ends here
