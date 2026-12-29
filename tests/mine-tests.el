;;; mine-tests.el --- Testes da configuração -*- lexical-binding: t; -*-

;;; Commentary:
;; Rode com tests/run.sh.  Os testes "security-*" abrem arquivos hostis de
;; mentira: se a mitigação falhar, eles só ligam `mine-test-pwned'.

;;; Code:

(require 'ert)
(require 'cl-lib)
(require 'flymake)
(require 'eglot)

(defvar mine-test-pwned nil)
(defun mine-test-pwn (&rest _) (interactive) (setq mine-test-pwned t))

(defmacro mine-test-with-project (files trusted &rest body)
  "Cria FILES ((NOME . TEXTO)...) num diretório e roda BODY nele."
  (declare (indent 2))
  `(let* ((dir (file-name-as-directory
                (file-truename (make-temp-file "mine-test-" t))))
          (default-directory dir)
          (trusted-content (and ,trusted (list (abbreviate-file-name dir))))
          (mine-test-pwned nil)
          (enable-local-variables :safe))
     (unwind-protect
         (progn
           (pcase-dolist (`(,name . ,text) ,files)
             (write-region text nil (expand-file-name name dir) nil 'silent))
           ,@body)
       (dolist (buffer (buffer-list))
         (when (string-prefix-p dir (or (buffer-file-name buffer) ""))
           (with-current-buffer buffer (set-buffer-modified-p nil))
           (let ((kill-buffer-query-functions nil)) (kill-buffer buffer))))
       (delete-directory dir t))))

(defun mine-test-wait (seconds predicate)
  "Espera até SECONDS por PREDICATE."
  (let ((end (+ (float-time) seconds)) result)
    (while (and (not (setq result (funcall predicate)))
                (< (float-time) end))
      (accept-process-output nil 0.1))
    result))

;;;; Segurança

(ert-deftest security-dir-locals-auto-mode ()
  "CVE-2026-131959: a segunda entrada é o que faz a primeira ser executada."
  (mine-test-with-project
      '((".dir-locals.el" . "((auto-mode-alist . ((\"\\\\.foo\\\\'\" mine-test-pwn t) (\"x\\\\'\" . conf-mode))))")
        ("x.foo" . "oi"))
      nil
    (find-file-noselect "x.foo")
    (should-not mine-test-pwned)))

(ert-deftest security-dir-locals-valid-mode-still-works ()
  (mine-test-with-project
      '((".dir-locals.el" . "((auto-mode-alist . ((\"\\\\.foo\\\\'\" . conf-mode))))")
        ("x.foo" . "a=1"))
      nil
    (with-current-buffer (find-file-noselect "x.foo")
      (should (derived-mode-p 'conf-mode)))))

(ert-deftest security-flymake-needs-trust ()
  "CVE-2026-96442."
  (dolist (trusted '(nil t))
    (mine-test-with-project '(("x.txt" . "oi")) trusted
      (with-current-buffer (find-file-noselect "x.txt")
        (setq-local flymake-diagnostic-functions (list #'mine-test-pwn))
        (flymake-mode 1)
        (flymake-start)
        (should (eq mine-test-pwned trusted))))))

(ert-deftest security-tramp-names ()
  "CVE-2026-79992 e CVE-2026-108976."
  (require 'tramp)
  (should-error (tramp-dissect-file-name "/ssh:a&touch x&@h:/f"))
  (should-error (tramp-dissect-file-name "/ssh:a#b@h:/f"))
  (should-error (tramp-dissect-file-name "/ssh:-oProxyCommand=x@h:/f"))
  (should (equal "h.com" (tramp-file-name-host
                          (tramp-dissect-file-name "/ssh:eu@h.com#22:/f")))))

(ert-deftest security-etags-names ()
  "CVE-2026-155802."
  (require 'etags-regen)
  (let (command)
    (cl-letf (((symbol-function 'etags-regen--process-file-region)
               (lambda (&rest args) (setq command (car (last args))))))
      (let ((etags-regen--tags-root "/tmp/") (etags-regen--tags-file "/tmp/TAGS"))
        (with-temp-buffer
          (etags-regen--append-tags "/tmp/ok.c" "/tmp/a;touch x;.c"
                                    "/tmp/$(id).c" "/tmp/--options=x"))))
    (should (string-search "ok.c" command))
    (should-not (string-match-p "touch\\|(id)\\|--options=x" command))))

(ert-deftest security-vhdl-ses-need-trust ()
  "CVE-2026-149590 e CVE-2026-155801."
  (mine-test-with-project '(("x.vhd" . "") ("y" . "-*- ses -*-")) nil
    (with-current-buffer (find-file-noselect "x.vhd")
      (should-not (derived-mode-p 'vhdl-mode)))
    (with-current-buffer (find-file-noselect "y")
      (should-not (derived-mode-p 'ses-mode)))))

(ert-deftest security-verilog-auto-lisp ()
  (mine-test-with-project
      '(("x.v" . "module x;\n/*AUTO_LISP(mine-test-pwn)*/\nendmodule\n")) nil
    (with-current-buffer (find-file-noselect "x.v")
      (should-error (verilog-auto) :type 'user-error)
      (should-not mine-test-pwned))))

(ert-deftest security-lsp-needs-trust ()
  (mine-test-with-project '(("x.c" . "int x;\n")) nil
    (with-current-buffer (find-file-noselect "x.c")
      (run-hooks 'post-command-hook)
      (should-not (eglot-current-server)))))

(ert-deftest security-package-archives ()
  (should (eq package-check-signature t))
  (dolist (archive package-archives)
    (should (string-match-p "\\`https://elpa\\.\\(non\\)?gnu\\.org/"
                            (cdr archive)))))

;;;; Linguagens, ponta a ponta

(defun mine-test-lsp (file text mode error-regexp completion)
  "Abre FILE com TEXT, espera MODE, um erro ERROR-REGEXP e COMPLETION.
COMPLETION é (PREFIXO . CANDIDATO) ou nil."
  (mine-test-with-project (list (cons file text)) t
    (let ((project-find-functions (list (lambda (_) (cons 'transient dir)))))
      (with-current-buffer (find-file-noselect file)
        (should (derived-mode-p mode))
        (apply #'eglot (eglot--guess-contact))
        (should (mine-test-wait 30 #'eglot-managed-p))
        (flymake-start)
        (should (mine-test-wait
                 30 (lambda ()
                      (seq-find (lambda (d)
                                  (string-match-p error-regexp
                                                  (flymake-diagnostic-text d)))
                                (flymake-diagnostics)))))
        ;; Os headers do sistema têm de ser encontrados.
        (should-not (seq-find (lambda (d)
                                (string-search "file not found"
                                               (flymake-diagnostic-text d)))
                              (flymake-diagnostics)))
        (when completion
          (goto-char (point-min))
          (search-forward (car completion))
          (should
           (mine-test-wait
            20 (lambda ()
                 (pcase (eglot-completion-at-point)
                   (`(,beg ,end ,table . ,_)
                    (seq-find (lambda (c) (string-search (cdr completion) c))
                              (all-completions
                               (buffer-substring beg end) table))))))))
        (ignore-errors (eglot-shutdown (eglot-current-server)))))))

(ert-deftest lang-c ()
  (mine-test-lsp "a.c" "#include <stdio.h>\nint main(void) {\n    int x = \"a\";\n    print\n}\n"
                 'c-ts-mode "conver" '("    print" . "printf")))

(ert-deftest lang-c++ ()
  (mine-test-lsp "a.cpp" "#include <vector>\n#include <string>\nint main() {\n    std::vector<int> v;\n    std::string s = 1.5.2;\n    v.push\n}\n"
                 'c++-ts-mode "." '("v.push" . "push_back")))

(ert-deftest lang-zig ()
  (mine-test-lsp "a.zig" "const std = @import(\"std\");\npub fn main() void {\n    const x = 1;\n    std.debug.pri\n}\n"
                 'zig-mode "." '("std.debug.pri" . "print")))

(ert-deftest lang-systemverilog ()
  "O erro de largura só o Verilator pega: prova que os dois rodam juntos."
  (mine-test-lsp "a.sv" "module a (\n  input  logic [7:0] x,\n  output logic [3:0] y\n);\n  assign y = x;\nendmodule\n"
                 'verilog-mode "verilator WIDTHTRUNC" nil))

(ert-deftest lang-common-lisp ()
  "Conecta o SLY ao SBCL, avalia e completa."
  (mine-test-with-project '(("a.lisp" . "(defun f (x) (* x 2))\n")) t
    (with-current-buffer (find-file-noselect "a.lisp")
      (should (derived-mode-p 'lisp-mode))
      (should (bound-and-true-p paredit-mode))
      (should (bound-and-true-p sly-mode))
      (save-window-excursion (sly "sbcl"))
      (should (mine-test-wait 45 #'sly-connected-p))
      (should (string-prefix-p "42" (cadr (sly-eval '(slynk:eval-and-grab-output "(* 6 7)")))))
      (should (string-search "multiple-value-bind"
                             (format "%s" (sly-eval '(slynk-completion:simple-completions
                                                      "multiple-value-b" "CL-USER")))))
      (let ((kill-buffer-query-functions nil)) (sly-quit-lisp-internal
       (sly-connection) 'sly-quit-sentinel t)))))

;;;; Interface

(ert-deftest ui-basics ()
  (should (memq 'ef-dream custom-enabled-themes))
  (should (bound-and-true-p vertico-mode))
  (should (bound-and-true-p global-corfu-mode))
  (should (commandp 'ef-themes-toggle))
  (should (commandp 'magit-status))
  (should (commandp 'dape))
  (should (commandp 'eat))
  ;; Comandos clássicos continuam onde sempre estiveram.
  (should (eq (keymap-lookup nil "C-s") 'isearch-forward))
  (should (eq (keymap-lookup nil "C-x C-f") 'find-file))
  (should (eq (keymap-lookup nil "M-x") 'execute-extended-command))
  (should (eq (keymap-lookup nil "M-.") 'xref-find-definitions)))

(ert-deftest ui-file-tree ()
  (mine-test-with-project '(("a.c" . "")) t
    (dired-sidebar-show-sidebar)
    (should (seq-find (lambda (b) (with-current-buffer b
                                    (derived-mode-p 'dired-sidebar-mode)))
                      (buffer-list)))
    (dired-sidebar-hide-sidebar)))

(provide 'mine-tests)
;;; mine-tests.el ends here
