;;; mine-ui.el --- Tema, fonte e janela -*- lexical-binding: t; -*-

;;; Code:

(tool-bar-mode -1)
(menu-bar-mode -1)                      ; F10 abre o menu quando precisar
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(column-number-mode 1)
(show-paren-mode 1)
(pixel-scroll-precision-mode 1)
(blink-cursor-mode -1)

;; Prot, autor do ef-themes, também é o autor dos temas modus do Emacs.
(setq modus-themes-to-toggle '(ef-dream ef-day)
      modus-themes-italic-constructs t
      modus-themes-bold-constructs t)
(mapc #'disable-theme custom-enabled-themes)
(require 'ef-themes)
(load-theme 'ef-dream t)
(keymap-global-set "<f5>" #'ef-themes-toggle)

(defun mine-ui-setup-frame (&optional frame)
  "Aplica fonte e espaçamento quando FRAME é gráfico."
  (with-selected-frame (or frame (selected-frame))
    (when (display-graphic-p)
      (when-let* ((font (seq-find (lambda (f) (find-font (font-spec :family f)))
                                  '("FiraCode Nerd Font Mono" "Fira Code"
                                    "JetBrains Mono" "DejaVu Sans Mono"))))
        (set-face-attribute 'default nil :family font :height 120)
        (set-face-attribute 'fixed-pitch nil :family font))
      (setq nerd-icons-font-family "FiraCode Nerd Font Mono")
      (spacious-padding-mode 1)
      ;; Uma vez basta, inclusive com emacs --daemon.
      (remove-hook 'server-after-make-frame-hook #'mine-ui-setup-frame))))

(if (daemonp)
    (add-hook 'server-after-make-frame-hook #'mine-ui-setup-frame)
  (mine-ui-setup-frame))

(provide 'mine-ui)
;;; mine-ui.el ends here
