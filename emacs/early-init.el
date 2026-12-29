;;; early-init.el --- Antes da primeira janela -*- lexical-binding: t; -*-

;; Menos coleta de lixo só durante a inicialização.
(setq gc-cons-threshold (* 64 1024 1024))
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 16 1024 1024))))

;; Os pacotes vêm do Guix; package.el não ativa nada sozinho.
(setq package-enable-at-startup nil)

;; Define a aparência antes de desenhar a janela, para não piscar.
(setq default-frame-alist
      '((tool-bar-lines . 0) (menu-bar-lines . 0) (vertical-scroll-bars)
        (width . 130) (height . 42)
        (background-color . "#232025") (foreground-color . "#efd5c5"))
      frame-inhibit-implied-resize t
      frame-resize-pixelwise t
      inhibit-startup-screen t)

;;; early-init.el ends here
