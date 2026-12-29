# Emacs Lisp: do básico ao médio

Como entender, manter e estender o seu Emacs. Para usar o editor no dia a dia,
veja [ATALHOS.md](ATALHOS.md).

O Emacs é um programa em Lisp que você modifica **enquanto ele roda**. Cada tecla
chama uma função, e você pode ler, trocar ou criar qualquer uma.

1. [Onde experimentar](#1-onde-experimentar)
2. [A linguagem](#2-a-linguagem)
3. [Mexer em texto](#3-mexer-em-texto)
4. [Criar comandos](#4-criar-comandos)
5. [Customizar](#5-customizar)
6. [Descobrir como algo funciona](#6-descobrir-como-algo-funciona)
7. [Manutenção desta configuração](#7-manutenção-desta-configuração)
8. [Criar coisas maiores](#8-criar-coisas-maiores)
9. [Quando dá erro](#9-quando-dá-erro)
10. [Testar](#10-testar)

## 1. Onde experimentar

Abra o buffer `*scratch*` (`C-x b`, digite `scratch`). Ele aceita Emacs Lisp e não
é salvo. Escreva `(+ 1 2)`, deixe o cursor **depois** do último parêntese e use
`C-x C-e`: o resultado aparece embaixo.

| Tecla | O que faz |
|---|---|
| `C-x C-e` | avalia a expressão antes do cursor |
| `C-u C-x C-e` | idem, e escreve o resultado no buffer |
| `C-M-x` | avalia a definição inteira em volta do cursor |
| `M-:` | avalia uma expressão, de qualquer lugar |
| `M-x ielm` | console interativo |

Avaliar vale na hora, mas só até fechar o Emacs. Para ficar, grave num arquivo
(seção 7). Se estragar algo experimentando, reinicie.

## 2. A linguagem

Tudo é uma lista: primeiro a função, depois os argumentos.

```elisp
(+ 1 2 3)                    ; => 6
(* 2 (+ 3 4))                ; => 14, de dentro para fora
(message "Olá, %s" "Marcus") ; mostra na linha de baixo
```

**Aspas simples** significam "não avalie, quero isto literalmente":

```elisp
(list 1 2 3)      ; => (1 2 3), chama a função list
'(1 2 3)          ; => (1 2 3), a lista em si
'fill-column      ; o nome da variável
fill-column       ; o valor dela
#'upcase          ; a função upcase, para passar adiante
```

### Variáveis

```elisp
(defvar mine-nome "Marcus" "Texto que explica a variável.") ; global
(setq mine-nome "Ana")                                      ; muda o valor

(let ((x 2)                  ; locais: só existem aqui dentro
      (y 3))
  (* x y))                   ; => 6

(let* ((x 2)                 ; let* deixa uma usar a anterior
       (dobro (* x 2)))
  dobro)                     ; => 4
```

Prefira `let`. Variável global é para configuração.

### Funções

```elisp
(defun mine-dobro (n)
  "Devolve o dobro de N."
  (* n 2))

(mine-dobro 21)              ; => 42

(defun mine-saudar (nome &optional formal)
  "Cumprimenta NOME; com FORMAL, usa outro tom."
  (if formal
      (format "Prezado(a) %s" nome)
    (format "Oi, %s" nome)))

(mine-saudar "Ana")          ; => "Oi, Ana"
(mine-saudar "Ana" t)        ; => "Prezado(a) Ana"
```

O valor da última expressão é o retorno. Não existe módulo nem *namespace*: por
isso todo nome seu começa com um prefixo, aqui `mine-`.

### Decisões

Falso é `nil`, que também é a lista vazia. **Todo o resto é verdadeiro**, até `0`
e `""`.

```elisp
(let ((n 7))
  (when (> n 5) (message "grande"))        ; só o "então"
  (unless (> n 5) (message "pequeno"))     ; o contrário
  (cond ((< n 0) "negativo")               ; vários casos
        ((= n 0) "zero")
        (t "positivo")))                   ; => "positivo"
```

| Comparar | Com |
|---|---|
| números | `=`, `<`, `>` |
| símbolos | `eq` |
| textos, listas, qualquer coisa | `equal` |

Usar `eq` em textos é um erro clássico: `(eq "a" "a")` pode dar `nil`.

### Listas e repetição

```elisp
(let ((langs '("lisp" "zig" "c")))
  (car langs)                              ; => "lisp", o primeiro
  (cdr langs)                              ; => ("zig" "c"), o resto
  (nth 1 langs)                            ; => "zig"
  (length langs)                           ; => 3
  (member "zig" langs)                     ; => ("zig" "c"), ou nil
  (mapcar #'upcase langs)                  ; => ("LISP" "ZIG" "C")
  (seq-filter (lambda (l) (> (length l) 1)) langs) ; => ("lisp" "zig")
  (dolist (l langs) (message "%s" l)))     ; repete para cada um
```

`lambda` é uma função sem nome. Pares de chave e valor são uma *alist*, formato
que você verá muito na configuração:

```elisp
(let ((portas '((http . 80) (ssh . 22))))
  (alist-get 'ssh portas))                 ; => 22
```

### Textos

```elisp
(concat "a" "b")                           ; => "ab"
(format "%s tem %d anos" "Ana" 30)         ; => "Ana tem 30 anos"
(string-trim "  oi  ")                     ; => "oi"
(split-string "a,b,c" ",")                 ; => ("a" "b" "c")
(string-replace "a" "o" "gata")            ; => "goto"
(string-match-p "^mine-" "mine-ui")        ; => 0, a posição; nil se não achar
```

Em regex, a barra é dobrada dentro do texto: `"\\.el\\'"` é "termina em .el".

## 3. Mexer em texto

Quase tudo age sobre o buffer atual, a partir do cursor (*point*).

| Função | O que faz |
|---|---|
| `(point)`, `(point-min)`, `(point-max)` | posição atual, início, fim |
| `(goto-char POS)` | move o cursor |
| `(insert "texto")` | escreve no cursor |
| `(delete-region INI FIM)` | apaga o trecho |
| `(buffer-substring-no-properties INI FIM)` | lê o trecho |
| `(re-search-forward REGEX nil t)` | acha o próximo; `nil` se não houver |
| `(line-beginning-position)` | início da linha |
| `(thing-at-point 'symbol t)` | palavra sob o cursor |

Dois companheiros essenciais:

- `save-excursion` devolve o cursor ao lugar depois de você passear;
- `with-temp-buffer` cria um buffer descartável, ótimo para processar texto.

```elisp
(defun mine-contar (regex)
  "Conta quantas vezes REGEX aparece no buffer."
  (save-excursion
    (goto-char (point-min))
    (let ((n 0))
      (while (re-search-forward regex nil t)
        (setq n (1+ n)))
      n)))

(with-temp-buffer
  (insert "TODO um\nfeito\nTODO dois\n")
  (mine-contar "^TODO"))                   ; => 2
```

## 4. Criar comandos

Uma função vira **comando** (dá para usar em `M-x` e em teclas) quando tem
`(interactive)`:

```elisp
(defun mine-inserir-data ()
  "Insere a data de hoje no cursor."
  (interactive)
  (insert (format-time-string "%d/%m/%Y")))
```

Avalie com `C-M-x` e teste: `M-x mine-inserir-data`.

O `interactive` também busca os argumentos:

| Forma | O comando recebe |
|---|---|
| `(interactive "sNome: ")` | um texto digitado |
| `(interactive "nQuantos: ")` | um número |
| `(interactive "fArquivo: ")` | um arquivo existente |
| `(interactive "r")` | início e fim da seleção |
| `(interactive "p")` | o número do `C-u` (1 se não houver) |

```elisp
(defun mine-ordenar-sem-repetir (inicio fim)
  "Ordena as linhas selecionadas, de INICIO a FIM, e tira as repetidas."
  (interactive "r")
  (save-restriction
    (narrow-to-region inicio fim)          ; enxerga só a seleção
    (sort-lines nil (point-min) (point-max))
    (delete-duplicate-lines (point-min) (point-max))))
```

Para escolher numa lista, `completing-read` já aparece com o Vertico:

```elisp
(defun mine-abrir-config (arquivo)
  "Abre um ARQUIVO desta configuração."
  (interactive
   (list (completing-read
          "Configuração: "
          (directory-files (expand-file-name "lisp" mine-directory)
                           nil "\\.el\\'")
          nil t)))
  (find-file (expand-file-name arquivo (expand-file-name "lisp" mine-directory))))
```

## 5. Customizar

São cinco ferramentas. Quase toda configuração é uma combinação delas.

**Variável**: muda um comportamento.

```elisp
(setq compilation-scroll-output t)   ; valor comum
(setq-default fill-column 100)       ; variável que cada buffer tem a sua
(setopt which-key-idle-delay 0.4)    ; opção de M-x customize: confere o tipo
```

Se um `setq` "não funciona", veja em `C-h v`. "Automatically becomes
buffer-local" pede `setq-default`. Se for opção customizável, tente `setopt`.

**Tecla**: liga a um comando. `C-c` seguido de **uma letra** é reservado para
você: nenhum pacote deveria usar. Aqui já têm dono `c`, `d`, `l`, `s`, `t` e `v`.

```elisp
(keymap-global-set "C-c n d" #'mine-inserir-data)      ; em todo lugar
(keymap-set emacs-lisp-mode-map "C-c n b" #'eval-buffer) ; só em Emacs Lisp
```

**Hook**: lista de funções chamadas quando algo acontece.

```elisp
(defun mine-texto-setup ()
  "Quebra visual de linha em arquivos de texto."
  (visual-line-mode 1))
(add-hook 'text-mode-hook #'mine-texto-setup)
```

Prefira função com nome a `lambda`: dá para tirar com `remove-hook`. Os mais úteis:
`prog-mode-hook`, `text-mode-hook`, `before-save-hook` e `NOME-mode-hook`.

**Esperar o pacote carregar**: necessário para mexer nas teclas dele.

```elisp
(with-eval-after-load 'dired
  (keymap-set dired-mode-map "b" #'dired-up-directory))
```

**Advice**: embrulha uma função que não é sua. É o último recurso, para quando não
há variável nem hook.

```elisp
(defun mine-avisar-salvo (&rest _)
  "Mostra a hora em que salvou."
  (message "Salvo às %s" (format-time-string "%H:%M")))
(advice-add 'save-buffer :after #'mine-avisar-salvo)
(advice-remove 'save-buffer #'mine-avisar-salvo)   ; desfaz
```

**Aparência**: ponha o cursor sobre a cor e use `C-u C-x =`. A linha `face` diz o
nome, e `M-x customize-face` altera.

## 6. Descobrir como algo funciona

É a habilidade mais importante: o Emacs responde quase tudo sobre si mesmo.

| Quero saber | Use |
|---|---|
| o que esta tecla faz | `C-h k` |
| o que é esta função / variável | `C-h f` / `C-h v` |
| quais atalhos valem aqui | `C-h m` |
| que comandos falam de um assunto | `M-x apropos-command` |
| em que tecla está um comando | `C-h w` |
| o código-fonte | `M-.` sobre o nome, ou o link no topo da ajuda |
| o manual | `C-h i`, item *Emacs Lisp Intro*, depois *Elisp* |

**Receita para mudar qualquer comportamento:**

1. `C-h k` na tecla mostra o nome do comando.
2. O link do arquivo na ajuda abre o código. Procure as variáveis que ele usa.
3. `C-h v` na variável mostra o que ela aceita.
4. Teste o valor com `M-:`.
5. Gostou? Grave no arquivo certo.

## 7. Manutenção desta configuração

O `init.el` só carrega os módulos de `emacs/lisp/`, um por assunto. A tabela
completa de "quero mudar X" está em [MANUTENCAO.md](MANUTENCAO.md#configuração).

| Onde | Para quê | Vai para o Git? |
|---|---|---|
| `emacs/lisp/mine-*.el` | o que vale nas duas máquinas | sim |
| `~/.emacs.d/local.el` | só desta máquina | não |
| `~/.emacs.d/custom.el` | escrito pelo `M-x customize`; não edite à mão | não |

### O ciclo de uma mudança

1. Abra o arquivo e escreva.
2. `C-M-x` na definição: vale na hora, sem reiniciar.
3. Use um pouco.
4. `tests/run.sh` confere o resto.
5. Reinicie o Emacs: prova que funciona do zero, não só na sessão atual.
6. `C-x g` faz o commit.

Mudou o valor num `defvar` ou `defcustom`? `C-M-x` aplica o novo, mas
`M-x eval-buffer` mantém o que a variável já tinha.

### Criar o seu módulo

Crie `emacs/lisp/mine-extras.el`:

```elisp
;;; mine-extras.el --- Meus comandos -*- lexical-binding: t; -*-

;;; Code:

(defun mine-extras-copiar-caminho ()
  "Copia o caminho do arquivo atual."
  (interactive)
  (if-let* ((arquivo (buffer-file-name)))
      (progn (kill-new arquivo)
             (message "Copiado: %s" arquivo))
    (user-error "Este buffer não tem arquivo")))

(keymap-global-set "C-c n p" #'mine-extras-copiar-caminho)

(provide 'mine-extras)
;;; mine-extras.el ends here
```

E acrescente `(require 'mine-extras)` no `init.el`, depois dos outros. Três
detalhes obrigatórios:

- a primeira linha com `lexical-binding: t`, senão `lambda` e `let` se comportam
  do jeito antigo;
- o nome no `provide` igual ao do arquivo;
- o prefixo `mine-extras-` nos nomes.

### Pacotes

Venha do Guix, nunca de `M-x package-install`. O passo a passo está em
[MANUTENCAO.md](MANUTENCAO.md#pacotes-do-emacs). Antes de instalar, veja se o
Emacs já não faz: `M-x apropos-command`.

Cuidado ao colar Lisp da internet: ele roda com todas as suas permissões. Leia
antes.

## 8. Criar coisas maiores

### Uma opção configurável

`defcustom` é um `defvar` que aparece no `M-x customize`:

```elisp
(defgroup mine-notas nil
  "Notas rápidas."
  :group 'convenience)

(defcustom mine-notas-arquivo (locate-user-emacs-file "notas.txt")
  "Arquivo onde as notas são gravadas."
  :type 'file
  :group 'mine-notas)

(defun mine-notas-anotar (texto)
  "Grava TEXTO, com data e hora, em `mine-notas-arquivo'."
  (interactive "sNota: ")
  (when (string-blank-p texto)
    (user-error "Nota vazia"))
  (write-region (format "%s  %s\n" (format-time-string "%F %R") texto)
                nil mine-notas-arquivo 'append 'silent)
  (message "Anotado"))
```

### Um modo menor

Um *minor mode* é um recurso que liga e desliga. Este destaca `TODO` e `FIXME`:

```elisp
(defvar mine-todo-regras
  '(("\\<\\(TODO\\|FIXME\\)\\>" 1 'warning prepend))
  "O que destacar, no formato de `font-lock-keywords'.")

(define-minor-mode mine-todo-mode
  "Destaca TODO e FIXME."
  :lighter " Todo"
  (if mine-todo-mode
      (font-lock-add-keywords nil mine-todo-regras)
    (font-lock-remove-keywords nil mine-todo-regras))
  (font-lock-flush))

(add-hook 'prog-mode-hook #'mine-todo-mode)
```

O `define-minor-mode` cria sozinho a variável, o comando e o hook.

### Um modo para um tipo de arquivo

Um *major mode* define como um tipo de arquivo se comporta. Parta sempre de um
existente: `text-mode`, `prog-mode` ou `special-mode` (só leitura). Este entende
listas `.tarefas`, com linhas `[ ] fazer` e `[x] feito`:

```elisp
(defun mine-tarefas-alternar ()
  "Marca ou desmarca a tarefa da linha atual."
  (interactive)
  (save-excursion
    (beginning-of-line)
    (cond ((looking-at "\\[ \\]") (replace-match "[x]"))
          ((looking-at "\\[x\\]") (replace-match "[ ]"))
          (t (user-error "Não há tarefa nesta linha")))))

(defvar-keymap mine-tarefas-mode-map
  :doc "Teclas de `mine-tarefas-mode'."
  "C-c C-c" #'mine-tarefas-alternar)

(define-derived-mode mine-tarefas-mode text-mode "Tarefas"
  "Modo para listas de tarefas."
  (setq font-lock-defaults
        '((("^\\[x\\].*$" . 'shadow)
           ("^\\[ \\]" . 'warning)))))

(add-to-list 'auto-mode-alist '("\\.tarefas\\'" . mine-tarefas-mode))
```

### Chamar um programa de fora

```elisp
(defun mine-git-branch ()
  "Devolve a branch atual, ou nil fora de um repositório."
  (with-temp-buffer
    (when (eql 0 (process-file "git" nil t nil "branch" "--show-current"))
      (string-trim (buffer-string)))))
```

`process-file` passa cada argumento separado, sem shell. Evite
`shell-command` com texto que veio de fora (nome de arquivo, por exemplo): um nome
malicioso viraria comando. O `process-file` espera o programa acabar; para algo
demorado, use `make-process`, que não trava a tela.

### Macros

Macro é código que escreve código. Você vai usar muitas (`when`, `defun`) e
escrever poucas: se uma função resolve, use função.

```elisp
(defmacro mine-cronometrar (&rest corpo)
  "Roda CORPO e devolve os segundos gastos."
  (declare (indent 0))
  `(let ((inicio (float-time)))            ; ` monta código
     ,@corpo                               ; ,@ encaixa o corpo aqui
     (- (float-time) inicio)))

(mine-cronometrar (sit-for 0.1))
```

Para ver no que ela se transforma, `M-x emacs-lisp-macroexpand` no início da
chamada.

## 9. Quando dá erro

`M-x toggle-debug-on-error` abre o *backtrace* no próximo erro: leia de cima para
baixo, o topo é onde quebrou. `q` fecha.

| Mensagem | Quase sempre é |
|---|---|
| `void-variable x` | nome errado, faltou aspas simples ou o pacote não carregou |
| `void-function x` | nome errado ou faltou `require` |
| `wrong-type-argument stringp nil` | esperava texto e recebeu `nil` |
| `wrong-number-of-arguments` | confira os argumentos com `C-h f` |
| `end-of-file` ao carregar | falta fechar parêntese |
| `invalid-function` | parêntese a mais: `((f))` em vez de `(f)` |

**Passo a passo (Edebug)**: `C-u C-M-x` na função e chame-a. `SPC` avança, `e`
avalia uma expressão ali, `c` continua e `q` sai. `C-M-x` normal tira.

**Ver um valor no meio do caminho**: `(message "x = %S" x)`, e leia em
`*Messages*` (`C-h e`).

**O Emacs não abre direito**: `emacs --debug-init` mostra onde quebrou, e
`emacs -Q` abre sem configuração para você consertar. Em último caso, `git diff`
mostra o que mudou desde que funcionava.

**Está lento**: `M-x profiler-start`, use um pouco, `M-x profiler-report`.

## 10. Testar

O ERT já vem no Emacs. `should` exige que a expressão seja verdadeira:

```elisp
(require 'ert)

(ert-deftest ui-dobro ()
  "O dobro de 21 é 42."
  (should (= 42 (mine-dobro 21)))
  (should-error (mine-dobro "texto")))
```

Rode com `M-x ert`. Para entrar em `tests/run.sh`, ponha em `tests/mine-tests.el`
com o nome começando por um dos grupos de lá, como `ui-`. Com outro começo, ele
seria ignorado em silêncio.

## Para praticar

1. Mude o tamanho da fonte só nesta máquina, no `local.el`.
2. Faça um comando que insere um cabeçalho de comentário com seu nome e a data.
3. Crie o `mine-extras.el` da seção 7 e ponha os dois lá.
4. Faça o `mine-notas` abrir o arquivo de notas com uma tecla.
5. No `mine-tarefas-mode`, conte quantas faltam, usando o `mine-contar`.

Depois disso, leia *An Introduction to Programming in Emacs Lisp*, que já vem no
Emacs em `C-h i`.
