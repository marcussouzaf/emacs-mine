;;; mine-guix.el --- Carrega o perfil Guix separado -*- lexical-binding: t; -*-

;;; Code:

(defvar mine-guix-profile
  (expand-file-name "~/.guix-extra-profiles/emacs-mine/emacs-mine")
  "Perfil Guix com os pacotes de guix/manifest.scm.")

(let ((site-lisp (expand-file-name "share/emacs/site-lisp" mine-guix-profile))
      (bin (expand-file-name "bin" mine-guix-profile))
      (native (expand-file-name "lib/emacs/native-site-lisp" mine-guix-profile)))
  (if (not (file-directory-p site-lisp))
      (display-warning 'mine "Pacotes ausentes: rode ./install.sh no repositório")
    (let ((dirs (seq-filter #'file-directory-p
                            (directory-files site-lisp t "\\`[^.]"))))
      (setq load-path (append dirs load-path))
      (dolist (dir dirs)
        (dolist (file (directory-files dir t "-autoloads\\.el\\'"))
          (load (file-name-sans-extension file) 'noerror 'nomessage))))
    (when (file-directory-p native)
      (add-to-list 'native-comp-eln-load-path native t))
    ;; No fim da lista: o gcc/clang do sistema continua tendo prioridade.
    (add-to-list 'exec-path bin t)
    (setenv "PATH" (concat (getenv "PATH") path-separator bin))
    (with-eval-after-load 'info
      (info-initialize)
      (add-to-list 'Info-directory-list
                   (expand-file-name "share/info" mine-guix-profile) t))
    (setq treesit-extra-load-path
          (list (expand-file-name "lib/tree-sitter" mine-guix-profile)))))

;; Depois de um `git pull' que mude os pacotes, lembra de reinstalar.
(defvar mine-directory)
(let ((read (lambda (&rest files)
              (with-temp-buffer
                (dolist (file files)
                  (goto-char (point-max))
                  (insert-file-contents file))
                (buffer-string))))
      (installed (expand-file-name "installed.scm" (file-name-directory mine-guix-profile)))
      (repo (expand-file-name "../guix/" mine-directory)))
  (when (and (file-exists-p installed)
             (not (equal (funcall read installed)
                         (funcall read (expand-file-name "channels.scm" repo)
                                  (expand-file-name "manifest.scm" repo)))))
    (display-warning 'mine "A lista de pacotes mudou: rode ./install.sh")))

(provide 'mine-guix)
;;; mine-guix.el ends here
