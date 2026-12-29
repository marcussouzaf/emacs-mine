;;; mine-system.el --- Diferenças entre WSL2 e Linux nativo -*- lexical-binding: t; -*-

;;; Commentary:
;; O que é só do WSL fica atrás de `mine-wsl-p'; no Debian nada disso liga.

;;; Code:

(defconst mine-wsl-p (and (getenv "WSL_DISTRO_NAME") t)
  "Não nil dentro do WSL.")

(defun mine-wsl-browse-url (url &rest _)
  "Abre URL (somente http ou https) no navegador padrão do Windows."
  (interactive "sURL: ")
  (unless (string-match-p "\\`https?://" url)
    (user-error "Só abro http(s): %s" url))
  ;; Sem shell no meio: URL é passada como um único argumento.
  (call-process "/mnt/c/Windows/explorer.exe" nil 0 nil url))

(when mine-wsl-p
  ;; Buscar programas em /mnt/c é lento e poderia achar um .exe por engano.
  (setq exec-path (seq-remove (lambda (dir) (string-prefix-p "/mnt/" dir))
                              exec-path))
  (when (file-exists-p "/mnt/c/Windows/explorer.exe")
    (setq browse-url-browser-function #'mine-wsl-browse-url)))

;; Em `emacs -nw' o clipboard passa pelo wl-clipboard: no Debian com Wayland
;; e também no WSL, onde o WSLg o liga ao Windows. Na janela gráfica o Emacs
;; já faz isso sozinho.
(defun mine-system--copy (text)
  "Envia TEXT ao clipboard."
  (if (display-graphic-p)
      (gui-select-text text)
    (let ((process-connection-type nil)
          (default-directory "/"))
      (let ((proc (start-process "wl-copy" nil "wl-copy")))
        (set-process-query-on-exit-flag proc nil)
        (process-send-string proc text)
        (process-send-eof proc)))))

(defun mine-system--paste ()
  "Lê o clipboard; nil se for igual ao último texto copiado aqui."
  (if (display-graphic-p)
      (gui-selection-value)
    (let ((text (with-temp-buffer
                  (let ((default-directory "/"))
                    (when (eq 0 (call-process "wl-paste" nil '(t nil) nil
                                              "--no-newline"))
                      (string-replace "\r" "" (buffer-string)))))))
      (unless (or (null text) (string-empty-p text)
                  (equal text (car kill-ring)))
        text))))

(when (and (getenv "WAYLAND_DISPLAY")
           (executable-find "wl-copy") (executable-find "wl-paste"))
  (setq interprogram-cut-function #'mine-system--copy
        interprogram-paste-function #'mine-system--paste))

(provide 'mine-system)
;;; mine-system.el ends here
