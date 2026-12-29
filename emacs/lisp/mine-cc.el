;;; mine-cc.el --- C e C++ com clangd e clang-tidy -*- lexical-binding: t; -*-

;;; Code:

(when (and (treesit-language-available-p 'c)
           (treesit-language-available-p 'cpp))
  (dolist (remap '((c-mode . c-ts-mode) (c++-mode . c++-ts-mode)
                   (c-or-c++-mode . c-or-c++-ts-mode)))
    (add-to-list 'major-mode-remap-alist remap)))

(setq-default c-basic-offset 4)
(setq c-ts-mode-indent-offset 4
      c-ts-mode-indent-style 'linux)

(dolist (hook '(c-mode-hook c++-mode-hook c-ts-mode-hook c++-ts-mode-hook))
  (add-hook hook #'mine-prog-eglot)
  (add-hook hook #'mine-cc-format-on-save))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((c-mode c-ts-mode c++-mode c++-ts-mode)
                 . ("clangd" "--background-index" "--clang-tidy"
                    "--completion-style=detailed" "--header-insertion=iwyu"
                    ;; Pergunta só aos compiladores do sistema onde ficam os
                    ;; headers; nunca a um caminho vindo do projeto.
                    "--query-driver=/usr/bin/gcc*,/usr/bin/g++*,/usr/bin/cc,/usr/bin/c++,/usr/bin/clang*"))))

(defun mine-cc--format ()
  "Formata com o clangd se o projeto tiver um .clang-format."
  (when (and (fboundp 'eglot-managed-p) (eglot-managed-p)
             (locate-dominating-file default-directory ".clang-format"))
    (eglot-format-buffer)))

(defun mine-cc-format-on-save ()
  "Ativa a formatação ao salvar neste buffer."
  (add-hook 'before-save-hook #'mine-cc--format nil t))

(provide 'mine-cc)
;;; mine-cc.el ends here
