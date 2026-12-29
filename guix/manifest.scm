;; Pacotes usados SOMENTE pelo Emacs, num perfil Guix separado
;; (~/.guix-extra-profiles/emacs-mine). O perfil padrão não é alterado.
(specifications->manifest
 '(;; Minibuffer e autocomplete
   "emacs-vertico" "emacs-orderless" "emacs-marginalia" "emacs-consult"
   "emacs-embark" "emacs-corfu" "emacs-cape"
   ;; Aparência
   "emacs-ef-themes" "emacs-modus-themes" "emacs-spacious-padding"
   "emacs-nerd-icons" "emacs-nerd-icons-dired" "emacs-nerd-icons-corfu"
   "emacs-rainbow-delimiters"
   ;; Árvore de arquivos (é o próprio Dired) e Git
   "emacs-dired-sidebar" "emacs-dired-hacks" "emacs-magit" "emacs-diff-hl"
   ;; Edição
   "emacs-paredit" "emacs-vundo" "emacs-wgrep" "emacs-eat"
   ;; Linguagens
   "emacs-sly" "emacs-macrostep" "emacs-zig-mode" "emacs-markdown-mode"
   "emacs-dape"
   "tree-sitter-c" "tree-sitter-cpp"
   ;; Verilog/SystemVerilog (o verilog-mode já vem no Emacs)
   "verilator" "iverilog"
   ;; Ferramentas: clangd, clang-tidy, clang-format, lldb, bear
   "clang" "lldb" "bear"))
