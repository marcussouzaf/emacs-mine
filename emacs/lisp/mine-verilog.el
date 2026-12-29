;;; mine-verilog.el --- Verilog e SystemVerilog -*- lexical-binding: t; -*-

;;; Commentary:
;; verilog-mode (do próprio Emacs) + Verible (LSP) + Verilator (linter).

;;; Code:

(defvar mine-verible-bin (expand-file-name "~/.local/share/emacs-mine/verible/bin")
  "Onde o install.sh coloca o Verible.")
(add-to-list 'exec-path mine-verible-bin t)

(add-to-list 'auto-mode-alist '("\\.s?vh?\\'" . verilog-mode))

;; Dois espaços, igual ao verible-verilog-format.
(setq verilog-indent-level 2
      verilog-indent-level-module 2
      verilog-indent-level-declaration 2
      verilog-indent-level-behavioral 2
      verilog-indent-level-directive 0
      verilog-case-indent 2
      verilog-cexp-indent 2
      verilog-auto-newline nil          ; não quebra linha sozinho após ";"
      verilog-auto-endcomments nil
      verilog-linter "verilator --lint-only -Wall"
      verilog-tool 'verilog-linter)

(add-hook 'verilog-mode-hook #'mine-prog-eglot)
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((verilog-mode :language-id "systemverilog")
                 . ("verible-verilog-ls" "--rules_config_search"))))

;;;; Verilator como backend do Flymake

(defvar-local mine-verilog--process nil "Verilator em execução neste buffer.")

(defun mine-verilog--diagnostics (source file)
  "Lê no buffer atual a saída do Verilator sobre FILE, cópia de SOURCE."
  (let (diags)
    (goto-char (point-min))
    (while (re-search-forward
            (concat "^%\\(Error\\|Warning\\)\\(?:-\\([A-Z0-9_]+\\)\\)?: "
                    (regexp-quote file)
                    ":\\([0-9]+\\):\\(?:\\([0-9]+\\):\\)? *\\(.*\\)$")
            nil t)
      (let* ((type (if (equal (match-string 1) "Error") :error :warning))
             (code (match-string 2))
             (line (string-to-number (match-string 3)))
             (col (and (match-string 4) (string-to-number (match-string 4))))
             (text (match-string 5))
             (region (flymake-diag-region source line col)))
        (when region
          (push (flymake-make-diagnostic
                 source (car region) (cdr region) type
                 (format "verilator%s: %s" (if code (concat " " code) "") text))
                diags))))
    (nreverse diags)))

(defun mine-verilog-flymake (report-fn &rest _)
  "Backend do Flymake: roda o Verilator e chama REPORT-FN."
  (unless (executable-find "verilator")
    (error "Verilator não encontrado; rode ./install.sh"))
  (when (process-live-p mine-verilog--process)
    (kill-process mine-verilog--process))
  (let* ((source (current-buffer))
         (dir (expand-file-name default-directory))
         (tmp (make-temp-file "mine-verilog-" t))
         ;; Mesmo nome de arquivo, para não gerar o aviso DECLFILENAME.
         (file (expand-file-name (file-name-nondirectory buffer-file-name) tmp)))
    (save-restriction
      (widen)
      (write-region nil nil file nil 'silent))
    (setq mine-verilog--process
          (make-process
           :name "mine-verilator" :noquery t :connection-type 'pipe
           :buffer (generate-new-buffer " *mine-verilator*")
           :command (list "verilator" "--lint-only" "-Wall" "--timing"
                          (concat "-I" dir) file)
           :sentinel
           (lambda (proc _event)
             (unless (process-live-p proc)
               (unwind-protect
                   (when (and (buffer-live-p source)
                              (eq proc (buffer-local-value
                                        'mine-verilog--process source)))
                     (with-current-buffer (process-buffer proc)
                       (funcall report-fn
                                (mine-verilog--diagnostics source file))))
                 (kill-buffer (process-buffer proc))
                 (delete-directory tmp t))))))))

(defun mine-verilog-setup-flymake ()
  "Soma o Verilator aos diagnósticos do buffer."
  (when (and (derived-mode-p 'verilog-mode) buffer-file-name)
    (add-hook 'flymake-diagnostic-functions #'mine-verilog-flymake nil t)
    (flymake-mode 1)))
(add-hook 'verilog-mode-hook #'mine-verilog-setup-flymake)
;; O Eglot substitui a lista de backends; devolve o Verilator a ela.
(add-hook 'eglot-managed-mode-hook #'mine-verilog-setup-flymake)

(provide 'mine-verilog)
;;; mine-verilog.el ends here
