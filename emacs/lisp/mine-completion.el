;;; mine-completion.el --- Minibuffer e autocomplete -*- lexical-binding: t; -*-

;;; Commentary:
;; Todos estes pacotes estendem a API de completion do próprio Emacs, em vez
;; de substituí-la. M-x, C-x C-f e M-. continuam sendo os comandos originais.

;;; Code:

;; Minibuffer
(vertico-mode 1)
(marginalia-mode 1)
(setq completion-styles '(orderless basic)
      completion-category-overrides '((file (styles basic partial-completion)))
      completion-category-defaults nil
      completion-ignore-case t
      read-buffer-completion-ignore-case t
      read-file-name-completion-ignore-case t)

;; Consult: versões com prévia de comandos conhecidos. C-s segue intocado.
(keymap-global-set "C-x b" #'consult-buffer)
(keymap-global-set "M-y" #'consult-yank-pop)
(keymap-global-set "M-g g" #'consult-goto-line)
(keymap-global-set "M-g i" #'consult-imenu)
(keymap-global-set "M-g f" #'consult-flymake)
(keymap-global-set "M-s l" #'consult-line)
(keymap-global-set "M-s r" #'consult-ripgrep)
(setq xref-show-xrefs-function #'consult-xref
      xref-show-definitions-function #'consult-xref)

;; Embark: ações sobre o que está no cursor.
(keymap-global-set "C-." #'embark-act)
(keymap-global-set "C-h B" #'embark-bindings)
(with-eval-after-load 'embark
  (require 'embark-consult nil 'noerror))

;; Autocomplete no código
(setq corfu-auto t
      corfu-auto-delay 0.15
      corfu-auto-prefix 2
      corfu-cycle t
      corfu-popupinfo-delay '(0.6 . 0.3)
      tab-always-indent 'complete
      text-mode-ispell-word-completion nil)
(global-corfu-mode 1)
(corfu-popupinfo-mode 1)                ; documentação ao lado
(with-eval-after-load 'corfu
  ;; TAB aceita; RET continua quebrando linha.
  (keymap-set corfu-map "TAB" #'corfu-insert)
  (keymap-set corfu-map "RET" nil)
  (when (require 'nerd-icons-corfu nil 'noerror)
    (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter)))

(add-hook 'completion-at-point-functions #'cape-dabbrev 80)
(add-hook 'completion-at-point-functions #'cape-file 70)

(provide 'mine-completion)
;;; mine-completion.el ends here
