;;; init.el --- Emacs para Common Lisp, C, C++, Zig e Verilog -*- lexical-binding: t; -*-

;;; Commentary:
;; ~/.emacs.d/init.el é um link para este arquivo. `file-truename' segue o
;; link, então os módulos são sempre lidos direto do repositório.

;;; Code:

(defconst mine-directory
  (file-name-directory (file-truename (or load-file-name buffer-file-name)))
  "Diretório real desta configuração, dentro do repositório Git.")

(add-to-list 'load-path (expand-file-name "lisp" mine-directory))

;; A ordem importa: segurança antes de abrir qualquer arquivo.
(require 'mine-security)
(require 'mine-guix)
(require 'mine-base)
(require 'mine-system)
(require 'mine-ui)
(require 'mine-completion)
(require 'mine-files)
(require 'mine-prog)
(require 'mine-lisp)
(require 'mine-cc)
(require 'mine-zig)
(require 'mine-verilog)
(require 'mine-clojure)

;; Ajustes feitos por M-x customize ficam fora do Git.
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;; Opcional: preferências só desta máquina (tamanho da fonte, por exemplo).
(load (locate-user-emacs-file "local.el") 'noerror 'nomessage)

;;; init.el ends here
