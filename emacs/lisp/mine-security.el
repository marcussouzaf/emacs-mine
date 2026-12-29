;;; mine-security.el --- Confiança e mitigação de CVEs -*- lexical-binding: t; -*-

;;; Commentary:
;; O Emacs 31.1 tem CVEs públicos cuja correção oficial só sai no 31.2.
;; As mitigações abaixo se desligam sozinhas a partir do 31.2.
;; Detalhes e fontes: docs/SEGURANCA.md

;;; Code:

(require 'cl-lib)
(require 'seq)

;;;; Política geral

(setq enable-local-eval nil             ; nunca executa `eval:' de arquivos
      enable-local-variables t          ; variável não segura: pergunta antes
      enable-remote-dir-locals nil
      gnutls-verify-error t)            ; certificado TLS inválido é erro

;; package.el só como reserva: arquivos oficiais e assinatura obrigatória.
(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/"))
      package-check-signature t)

;;;; Projetos confiáveis

;; LSP, linters e build executam código do projeto (um build.zig, por
;; exemplo). Por isso só ligam sozinhos em diretórios marcados aqui.
(defvar mine-directory)
(add-to-list 'trusted-content
             (abbreviate-file-name
              (file-name-directory (directory-file-name mine-directory))))

(defun mine-trust-project ()
  "Marca o projeto atual como confiável e liga o LSP e o linter nele."
  (interactive)
  (require 'project)
  (let* ((project (project-current))
         (dir (abbreviate-file-name
               (file-name-as-directory
                (file-truename (if project (project-root project)
                                 default-directory))))))
    (when (member dir '("/" "~/"))
      (user-error "Diretório amplo demais para confiar: %s" dir))
    (when (yes-or-no-p
           (format "Confiar em %s? O Emacs poderá executar código dele. " dir))
      (customize-save-variable 'trusted-content
                               (cl-adjoin dir trusted-content :test #'equal))
      (when (and buffer-file-name (not (buffer-modified-p)))
        (revert-buffer t t))
      (message "Projeto confiável: %s" dir))))

(keymap-global-set "C-c t" #'mine-trust-project)

;;;; Mitigações para Emacs < 31.2

(defun mine-security--safe-dir-local-mode-p (entry)
  "Não nil se ENTRY, de um `auto-mode-alist' local, aponta para um modo real."
  (let ((mode (cdr-safe entry)))
    (when (and (consp mode) (not (functionp mode)))
      (setq mode (car mode)))
    (and (stringp (car-safe entry))
         (set-auto-mode--dir-local-valid-p mode))))

(defun mine-security--filter-dir-local-modes (args)
  "CVE-2026-131959: valida as entradas em ARGS antes de executá-las."
  (pcase-let ((`(,alist ,keep ,dir-local) args))
    (list (if dir-local
              (seq-filter #'mine-security--safe-dir-local-mode-p alist)
            alist)
          keep dir-local)))

(defun mine-security--guard-flymake (orig backend &rest args)
  "CVE-2026-96442: só roda BACKEND em conteúdo confiável.
ORIG e ARGS vêm de `flymake--run-backend'."
  (if (or (trusted-content-p)
          (eq backend 'eglot-flymake-backend) ; o Eglot já exige confiança
          (function-get backend 'flymake-always-safe))
      (apply orig backend args)
    (flymake--disable-backend backend "conteúdo não confiável")))

(defun mine-security--check-tramp (vec)
  "CVE-2026-79992 e CVE-2026-108976: recusa usuário ou host suspeito em VEC."
  (let ((user (tramp-file-name-user vec))
        (host (tramp-file-name-host vec)))
    (when (or (and (stringp user)
                   (string-match-p
                    "\\`-\\|[]/\\^$!#&?*:;,|[{}()<>`'\"[:blank:][:cntrl:]]"
                    user))
              (and (stringp host)
                   (string-match-p
                    "\\`-\\|[\\$!&?*;|{}()<>`'\"[:blank:][:cntrl:]]" host)))
      (user-error "Nome remoto recusado por segurança: %S@%S" user host)))
  vec)

(defun mine-security--safe-tag-files (files)
  "CVE-2026-155802: remove de FILES nomes que o shell interpretaria."
  (seq-filter
   (lambda (file)
     (and (string-match-p "\\`[[:alnum:]_./~+@%=:,-]+\\'" file)
          (not (string-match-p "\\(?:\\`\\|/\\)-" file))))
   files))

(defun mine-security-vhdl-mode ()
  "CVE-2026-149590: `vhdl-mode' só em conteúdo confiável."
  (interactive)
  (if (trusted-content-p) (vhdl-mode) (prog-mode)))

(defun mine-security-ses-mode ()
  "CVE-2026-155801: `ses-mode' só em conteúdo confiável."
  (interactive)
  (if (trusted-content-p) (ses-mode) (text-mode)))

(when (version< emacs-version "31.2")
  (advice-add 'set-auto-mode--apply-alist :filter-args
              #'mine-security--filter-dir-local-modes)
  (with-eval-after-load 'flymake
    (advice-add 'flymake--run-backend :around #'mine-security--guard-flymake))
  (with-eval-after-load 'tramp
    (advice-add 'tramp-dissect-file-name :filter-return
                #'mine-security--check-tramp))
  (with-eval-after-load 'etags-regen
    (advice-add 'etags-regen--append-tags :filter-args
                #'mine-security--safe-tag-files))
  (add-to-list 'major-mode-remap-alist '(vhdl-mode . mine-security-vhdl-mode))
  (add-to-list 'major-mode-remap-alist '(ses-mode . mine-security-ses-mode)))

;;;; Verilog AUTOs

;; Não é CVE: C-c C-a executa, por projeto, o Lisp escrito em comentários
;; AUTO_LISP do arquivo. Vale para qualquer versão do Emacs.
(defun mine-security--guard-verilog-auto (&rest _)
  "Recusa expandir AUTOs em arquivo não confiável."
  (unless (trusted-content-p)
    (user-error "AUTOs podem executar Lisp do arquivo; confie com C-c t")))
(with-eval-after-load 'verilog-mode
  (advice-add 'verilog-auto :before #'mine-security--guard-verilog-auto))

(provide 'mine-security)
;;; mine-security.el ends here
