# Common Lisp: do básico ao médio

Da primeira expressão a um sistema com Postgres em contêiner. Para instalar e
atualizar o SBCL e o Quicklisp, veja [COMMON-LISP.md](COMMON-LISP.md).

1. [Programar conversando com o programa](#1-programar-conversando-com-o-programa)
2. [A linguagem](#2-a-linguagem)
3. [Objetos, erros e macros](#3-objetos-erros-e-macros)
4. [Formatar o código](#4-formatar-o-código)
5. [Juntar arquivos: de uma pasta a um sistema](#5-juntar-arquivos-de-uma-pasta-a-um-sistema)
6. [Um projeto completo](#6-um-projeto-completo)
7. [Postgres](#7-postgres)
8. [Testes](#8-testes)
9. [Gerar um executável](#9-gerar-um-executável)
10. [Docker](#10-docker)
11. [REPL dentro do contêiner, com segurança](#11-repl-dentro-do-contêiner-com-segurança)
12. [Podman](#12-podman)
13. [Quando dá erro](#13-quando-dá-erro)

## 1. Programar conversando com o programa

Em Lisp você não escreve tudo, compila e roda. Você deixa o programa **ligado** e
vai trocando pedaços dele. O ciclo:

1. `M-x sly` liga o SBCL e abre o REPL.
2. Abra um arquivo `.lisp` e escreva uma função.
3. `C-c C-c` com o cursor nela: só ela é compilada, e já vale.
4. `C-c C-z` vai ao REPL: chame a função e veja.
5. Volte, mude, `C-c C-c` de novo. Nada reinicia e nenhum dado se perde.

| Tecla | O que faz |
|---|---|
| `C-c C-c` | compila a definição do cursor |
| `C-c C-k` | compila e carrega o arquivo inteiro |
| `C-x C-e` | avalia a expressão antes do cursor |
| `C-c C-r` | avalia a seleção |
| `C-c C-z` | vai ao REPL |
| `C-c ~` | REPL no mesmo pacote e pasta do arquivo |
| `C-c C-d C-d` | documentação do símbolo |
| `M-.` / `M-,` | ir à definição / voltar |
| `C-c C-w C-c` | quem chama esta função? |
| `C-c I` | inspecionar um valor |
| `C-c C-m` | ver no que a macro se transforma |
| `C-c C-t` | ligar/desligar *trace*: mostra cada chamada |

Veja funcionando. Avalie isto; a contagem aparece no REPL:

```lisp
(defun passo (n)
  (format t "contando ~a~%" n))

(defvar *ligado* t)

(defvar *linha*
  (let ((saida *standard-output*))
    (sb-thread:make-thread
     (lambda ()
       (let ((*standard-output* saida))
         (loop for n from 1
               while *ligado*
               do (passo n)
                  (sleep 1)))))))
```

Com ele rodando, troque o texto dentro de `passo` e use `C-c C-c`: a saída muda na
hora. Para parar, avalie `(setf *ligado* nil)`.

Sem o Emacs, também dá para rodar um arquivo:

```bash
sbcl --script ola.lisp          # roda e sai; ignora o ~/.sbclrc, logo sem Quicklisp
sbcl --load ola.lisp            # carrega e deixa o REPL aberto
sbcl --non-interactive --load ola.lisp   # carrega com Quicklisp e sai
```

## 2. A linguagem

Se já leu o [EMACS-LISP.md](EMACS-LISP.md), você conhece a forma: parênteses, com
a função primeiro. `;` comenta e `; =>` aqui mostra o resultado.

### Valores e variáveis

```lisp
(+ 1 2 3)                          ; => 6
(/ 1 3)                            ; => 1/3
(expt 2 100)                       ; => 1267650600228229401496703205376

(defparameter *limite* 10 "Configuração: reavaliar troca o valor.")
(defvar *cache* nil "Estado: reavaliar mantém o que já tinha.")
(defconstant +dias+ 7 "Nunca muda.")

(let ((x 2) (y 3))
  (* x y))                         ; => 6

(setf *limite* 20)                 ; muda um valor
```

Os `*asteriscos*` marcam variável global. Não é enfeite: ela é **dinâmica**, ou
seja, um `let` a troca para tudo o que for chamado ali dentro e depois a devolve.

```lisp
(defun mostrar-limite () *limite*)
(let ((*limite* 99)) (mostrar-limite))   ; => 99
```

### Funções

```lisp
(defun saudar (nome &key (saudacao "Olá") formal)
  "Cumprimenta NOME."
  (format nil "~a, ~:[~;Sr(a). ~]~a" saudacao formal nome))

(saudar "Ana")                          ; => "Olá, Ana"
(saudar "Ana" :saudacao "Oi" :formal t) ; => "Oi, Sr(a). Ana"
```

`&key` dá argumentos com nome, `&optional` opcionais e `&rest` uma lista com o
resto. Prefira `&key` a partir de três argumentos.

### Decisões

Só `nil` é falso.

```lisp
(defun classificar (n)
  (cond ((minusp n) :negativo)
        ((zerop n) :zero)
        (t :positivo)))
(classificar 5)                    ; => :POSITIVO

(case :zig                         ; compara com valores fixos
  ((:c :zig) "compilada")
  (t "outra"))                     ; => "compilada"
```

| Comparar | Use |
|---|---|
| números | `=` |
| símbolos e `:palavras` | `eq` |
| textos | `string=`, ou `string-equal` para ignorar maiúsculas |
| listas e em geral | `equal` |

### Coleções

```lisp
(defparameter *nums* (list 3 1 2))
(first *nums*)                     ; => 3
(rest *nums*)                      ; => (1 2)
(mapcar #'1+ *nums*)               ; => (4 2 3)
(remove-if #'oddp *nums*)          ; => (2)
(reduce #'+ *nums*)                ; => 6
(sort (copy-list *nums*) #'<)      ; => (1 2 3)

(defparameter *idades* (make-hash-table :test #'equal))
(setf (gethash "Ana" *idades*) 30)
(gethash "Ana" *idades* 0)         ; => 30
```

Duas pegadinhas: `sort` **estraga** a lista original, por isso o `copy-list`; e
tabela com chave de texto precisa de `:test #'equal`.

### Repetição

```lisp
(loop for x in '(1 2 3 4)
      when (evenp x) collect (* x x))   ; => (4 16)
(loop for i from 1 to 10 sum i)         ; => 55
(dolist (x '(a b)) (print x))
(dotimes (i 3) (print i))
```

### Textos e arquivos

```lisp
(format nil "~a tem ~d anos" "Ana" 30)  ; => "Ana tem 30 anos"
(format nil "~{~a~^, ~}" '(1 2 3))      ; => "1, 2, 3"
(string-upcase "lisp")                  ; => "LISP"
(subseq "common lisp" 0 6)              ; => "common"
(parse-integer "42")                    ; => 42

(with-open-file (s "/tmp/oi.txt" :direction :output :if-exists :supersede)
  (write-line "oi" s))                  ; fecha sozinho, mesmo com erro
(uiop:read-file-lines "/tmp/oi.txt")    ; => ("oi")
```

`~a` mostra para gente, `~s` mostra como o Lisp leria e `~%` quebra a linha.

> **Segurança:** nunca use `read` ou `read-from-string` em texto que veio de fora.
> O leitor do Lisp pode executar código (`#.(...)`). Use `parse-integer` ou uma
> biblioteca de JSON.

### Pacotes

Pacote é o *namespace*. `pacote:nome` é público; `pacote::nome` fura a fila e pega
o interno, aceitável no REPL e ruim no código.

```lisp
(defpackage #:geometria
  (:use #:cl)
  (:export #:area))
(in-package #:geometria)

(defun area (lado) (* lado lado))

(in-package #:cl-user)
(geometria:area 3)                 ; => 9
```

Só dê `:use` em `#:cl`. Para as outras, `:local-nicknames` cria um apelido curto,
como no projeto da seção 6.

## 3. Objetos, erros e macros

### Classes e métodos

Os métodos não moram dentro da classe: a função genérica escolhe qual rodar pelo
tipo dos argumentos.

```lisp
(defclass forma () ())
(defclass circulo (forma)
  ((raio :initarg :raio :reader raio :type real)))
(defclass retangulo (forma)
  ((lados :initarg :lados :reader lados)))

(defgeneric area (forma)
  (:documentation "Área da FORMA."))
(defmethod area ((f circulo)) (* 3 (raio f) (raio f)))
(defmethod area ((f retangulo)) (reduce #'* (lados f)))

(area (make-instance 'retangulo :lados '(2 5)))   ; => 10
```

Mudou a classe com o programa rodando? Os objetos que já existem se atualizam.

### Erros

Você define condições, sinaliza com `error` e trata com `handler-case`:

```lisp
(define-condition saldo-insuficiente (error)
  ((falta :initarg :falta :reader falta))
  (:report (lambda (c s) (format s "Faltam ~a reais" (falta c)))))

(defun sacar (saldo valor)
  (if (> valor saldo)
      (error 'saldo-insuficiente :falta (- valor saldo))
      (- saldo valor)))

(handler-case (sacar 10 25)
  (saldo-insuficiente (c) (falta c)))             ; => 15
```

`unwind-protect` garante a limpeza, com ou sem erro. É o que os `with-...` usam.

O diferencial do Lisp são os **restarts**: quem deu erro oferece saídas, e o
programa continua do ponto em que parou, sem perder nada.

```lisp
(defun ler-numero (texto)
  (restart-case (parse-integer texto)
    (usar-valor (v)
      :report "Informar outro valor."
      :interactive (lambda () (list (read)))
      v)))

(handler-bind ((error (lambda (c)
                        (declare (ignore c))
                        (invoke-restart 'usar-valor 0))))
  (mapcar #'ler-numero '("1" "x" "3")))           ; => (1 0 3)
```

Sem tratamento, abre o debugger do SLY com essa lista: tecle o número da saída.
`v` abre o código do quadro, `t` mostra as variáveis dele e `q` desiste. Dá para
corrigir a função, `C-c C-c` e escolher *retry*.

### Macros

Macro recebe código e devolve código. Use quando precisa controlar **se** ou
**quando** algo é avaliado; para o resto, função.

```lisp
(defmacro com-tempo (&body corpo)
  "Roda CORPO; devolve o resultado e os segundos gastos."
  (let ((inicio (gensym)))                        ; nome que não colide
    `(let ((,inicio (get-internal-real-time)))
       (values (progn ,@corpo)
               (/ (- (get-internal-real-time) ,inicio)
                  internal-time-units-per-second)))))

(com-tempo (+ 1 1))                               ; => 2
```

## 4. Formatar o código

Não há um `gofmt` do Lisp: o padrão é a indentação do editor. O Paredit cuida dos
parênteses e o SLY da indentação.

| Tecla | O que faz |
|---|---|
| `M-q` | reindenta a definição do cursor |
| `C-x h` e `C-M-\` | reindenta o arquivo |
| `TAB` | reindenta a linha |

**Conecte o SLY antes** (`M-x sly`). Sem ele, o Emacs indenta `if` e os `with-...`
no estilo errado. Conectado, ele aprende até as **suas** macros: as que usam
`&body` recebem a indentação certa.

Para formatar sozinho ao salvar, ponha em `emacs/lisp/mine-lisp.el`, antes do
`provide`:

```elisp
(defun mine-lisp-formatar ()
  "Reindenta o buffer, se o SLY estiver conectado."
  (when (and (fboundp 'sly-connected-p) (sly-connected-p))
    (let ((inhibit-message t))
      (indent-region (point-min) (point-max)))))

(add-hook 'lisp-mode-hook
          (lambda ()
            (add-hook 'before-save-hook #'mine-lisp-formatar nil t)))
```

Em projeto dos outros, isso pode reindentar o arquivo inteiro e sujar o diff.

**Convenções**: `nomes-com-hifen`, `*global*`, `+constante+`, pergunta termina em
`-p` (`feita-p`), dois espaços, parênteses finais todos juntos e linhas de até uns
100 caracteres.

## 5. Juntar arquivos: de uma pasta a um sistema

### Poucos arquivos soltos

```lisp
(load (merge-pathnames "util.lisp" *load-truename*))   ; ao lado deste arquivo
```

Serve para rascunho. Com mais de dois arquivos, use o ASDF.

### Um sistema (ASDF)

O ASDF já vem no SBCL. Um arquivo `.asd` na raiz lista os arquivos e a ordem. As
pastas são `:module`, e podem ficar uma dentro da outra:

```lisp
(defsystem "loja"
  :pathname "src/"                          ; tudo abaixo parte daqui
  :serial t                                 ; carrega na ordem escrita
  :components
  ((:file "pacotes")                        ; src/pacotes.lisp
   (:module "nucleo"                        ; src/nucleo/
    :components
    ((:file "produto")                      ; src/nucleo/produto.lisp
     (:module "precos"                      ; src/nucleo/precos/
      :components ((:file "desconto")))))   ; src/nucleo/precos/desconto.lisp
   (:file "principal")))
```

Carregue com `(ql:quickload "loja")`, que também baixa as dependências, ou
`(asdf:load-system "loja")`, que não acessa a rede. Só recompila o que mudou.

Criou um arquivo novo? Ele só existe para o sistema depois de entrar no `.asd`.

### Como o Lisp acha o seu projeto

Escolha **um** jeito:

**a) Link em `local-projects`**, o mais simples. O projeto fica onde você quiser:

```bash
ln -s ~/projetos/loja ~/.quicklisp/local-projects/
```

Depois, `(ql:register-local-projects)` no REPL.

**b) Uma pasta inteira de projetos**, em
`~/.config/common-lisp/source-registry.conf.d/50-projetos.conf`:

```lisp
(:tree (:home "projetos/lisp/"))
```

Vale para tudo ali dentro, em qualquer profundidade. Para reler sem reiniciar:
`(asdf:clear-source-registry)`.

**c) Só desta vez**, útil em script e em CI:

```bash
CL_SOURCE_REGISTRY="$PWD//:" sbcl --eval '(ql:quickload "loja")'
```

### Usar o seu código como biblioteca

Não há nada especial: todo sistema é uma biblioteca. Com a pasta `utilidades/`
achável por um dos jeitos acima, o outro projeto só declara:

```lisp
:depends-on ("utilidades" "alexandria")     ; a sua e uma do Quicklisp
```

E chama `utilidades:funcao`. O que não estiver no `:export` do pacote é interno.

### Arquivos que não são Lisp

Para abrir um SQL ou modelo que mora no projeto, sem depender da pasta atual:

```lisp
(asdf:system-relative-pathname "loja" "dados/config.json")
```

Num executável isso aponta para a máquina onde ele foi gerado. Lá, embuta o
conteúdo na compilação ou receba o caminho por variável de ambiente.

## 6. Um projeto completo

Um gerenciador de tarefas de linha de comando com Postgres. É pequeno, mas tem a
estrutura de um sistema de verdade: **o núcleo não sabe que o banco existe**, por
isso é testado sem banco nenhum.

```text
tarefas/
├── tarefas.asd
├── src/
│   ├── pacotes.lisp
│   ├── nucleo/tarefa.lisp        regras, sem banco
│   ├── banco/conexao.lisp
│   ├── banco/repositorio.lisp    todo o SQL fica aqui
│   └── principal.lisp            linha de comando
├── testes/testes.lisp
├── docker/
├── Dockerfile
├── compose.yaml
└── segredos/                     nunca vai para o Git
```

Crie a pasta e ligue-a ao Quicklisp:

```bash
mkdir -p ~/projetos/tarefas && cd ~/projetos/tarefas && git init
ln -s "$PWD" ~/.quicklisp/local-projects/
```

**`.gitignore`**

```text
segredos/
bin/
*.fasl
```

**`tarefas.asd`**

```lisp
(defsystem "tarefas"
  :description "Tarefas na linha de comando, com Postgres"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("postmodern")
  :pathname "src/"
  :components
  ((:file "pacotes")
   (:module "nucleo"
    :depends-on ("pacotes")
    :components ((:file "tarefa")))
   (:module "banco"
    :depends-on ("nucleo")
    :components ((:file "conexao")
                 (:file "repositorio" :depends-on ("conexao"))))
   (:file "principal" :depends-on ("nucleo" "banco")))
  :build-operation "program-op"
  :build-pathname "../bin/tarefas"
  :entry-point "tarefas:principal"
  :in-order-to ((test-op (test-op "tarefas/testes"))))

(defsystem "tarefas/testes"
  :depends-on ("tarefas" "fiveam")
  :pathname "testes/"
  :components ((:file "testes"))
  :perform (test-op (o c)
             (unless (symbol-call :fiveam :run! :tarefas)
               (error "Há testes falhando"))))
```

**`src/pacotes.lisp`**

```lisp
(defpackage #:tarefas.nucleo
  (:use #:cl)
  (:export #:tarefa #:tarefa-id #:tarefa-titulo #:tarefa-feita-p
           #:validar-titulo #:titulo-invalido #:resumo))

(defpackage #:tarefas.banco
  (:use #:cl)
  (:local-nicknames (#:pg #:postmodern)
                    (#:nucleo #:tarefas.nucleo))
  (:export #:com-banco #:preparar #:adicionar #:listar #:concluir))

(defpackage #:tarefas
  (:use #:cl)
  (:local-nicknames (#:nucleo #:tarefas.nucleo)
                    (#:banco #:tarefas.banco))
  (:export #:principal))
```

**`src/nucleo/tarefa.lisp`**

```lisp
(in-package #:tarefas.nucleo)

(defclass tarefa ()
  ((id :initarg :id :reader tarefa-id)
   (titulo :initarg :titulo :reader tarefa-titulo)
   (feita :initarg :feita :initform nil :reader tarefa-feita-p)))

(define-condition titulo-invalido (error)
  ((motivo :initarg :motivo :reader motivo))
  (:report (lambda (c s) (format s "Título inválido: ~a" (motivo c)))))

(defun validar-titulo (texto)
  "Devolve TEXTO sem espaços nas pontas, ou sinaliza TITULO-INVALIDO."
  (let ((titulo (string-trim '(#\Space #\Tab #\Newline) texto)))
    (cond ((string= titulo "")
           (error 'titulo-invalido :motivo "está vazio"))
          ((> (length titulo) 200)
           (error 'titulo-invalido :motivo "passa de 200 letras"))
          (t titulo))))

(defgeneric resumo (coisa)
  (:documentation "Uma linha de texto que descreve COISA."))

(defmethod resumo ((tarefa tarefa))
  (format nil "~3d [~:[ ~;x~]] ~a"
          (tarefa-id tarefa) (tarefa-feita-p tarefa) (tarefa-titulo tarefa)))
```

**`src/principal.lisp`**

```lisp
(in-package #:tarefas)

(defun ajuda ()
  (format t "Uso: tarefas listar | adicionar TÍTULO | concluir NÚMERO~%"))

(defun executar (argumentos)
  "Roda o comando em ARGUMENTOS, uma lista de textos."
  (destructuring-bind (&optional comando valor &rest sobra) argumentos
    (flet ((comando-p (nome com-valor)
             (and (equal comando nome)
                  (null sobra)
                  (eq (and valor t) com-valor))))
      (cond ((comando-p "listar" nil)
             (dolist (tarefa (banco:com-banco (banco:preparar) (banco:listar)))
               (write-line (nucleo:resumo tarefa))))
            ((comando-p "adicionar" t)
             (let ((titulo (nucleo:validar-titulo valor)))
               (format t "Criada: ~a~%"
                       (banco:com-banco
                         (banco:preparar)
                         (banco:adicionar titulo)))))
            ((comando-p "concluir" t)
             (let ((id (parse-integer valor)))
               (format t "~:[Não existe~;Concluída~]: ~a~%"
                       (banco:com-banco (banco:preparar) (banco:concluir id))
                       id)))
            (t (ajuda))))))

(defun principal ()
  "Entrada do executável: erro vira uma mensagem curta, não o debugger."
  (handler-case (executar (uiop:command-line-arguments))
    (error (e)
      (format *error-output* "Erro: ~a~%" e)
      (uiop:quit 1))))
```

## 7. Postgres

O [Postmodern](https://marijnhaverbeke.nl/postmodern/) fala direto com o Postgres,
sem precisar da `libpq`.

**`src/banco/conexao.lisp`**

```lisp
(in-package #:tarefas.banco)

(defun ambiente (nome padrao)
  (or (uiop:getenvp nome) padrao))

(defun senha ()
  "Lê a senha do arquivo em PGPASSWORD_FILE; ela nunca fica no código."
  (let ((arquivo (uiop:getenvp "PGPASSWORD_FILE")))
    (unless arquivo
      (error "Defina PGPASSWORD_FILE com o caminho do arquivo da senha"))
    (string-trim '(#\Space #\Newline #\Return)
                 (uiop:read-file-string arquivo))))

(defun chamar-com-banco (funcao)
  (pg:with-connection (list (ambiente "PGDATABASE" "tarefas")
                            (ambiente "PGUSER" "tarefas")
                            (senha)
                            (ambiente "PGHOST" "127.0.0.1")
                            :port (parse-integer (ambiente "PGPORT" "5432")))
    (funcall funcao)))

(defmacro com-banco (&body corpo)
  "Roda CORPO com uma conexão aberta e a fecha no fim, mesmo com erro."
  `(chamar-com-banco (lambda () ,@corpo)))
```

**`src/banco/repositorio.lisp`**

```lisp
(in-package #:tarefas.banco)

(defun preparar ()
  "Cria a tabela, se ainda não existir."
  (pg:execute "set client_min_messages = warning")
  (pg:execute "create table if not exists tarefa (
                 id     integer generated always as identity primary key,
                 titulo text    not null check (length(titulo) between 1 and 200),
                 feita  boolean not null default false)"))

(defun adicionar (titulo)
  "Grava uma tarefa e devolve o número dela."
  (pg:query "insert into tarefa (titulo) values ($1) returning id"
            titulo :single))

(defun listar ()
  (loop for (id titulo feita)
          in (pg:query "select id, titulo, feita from tarefa order by id")
        collect (make-instance 'nucleo:tarefa
                               :id id :titulo titulo :feita feita)))

(defun concluir (id)
  "Marca a tarefa ID como feita. Devolve NIL se ela não existir."
  (plusp (pg:execute "update tarefa set feita = true where id = $1" id)))
```

As regras que importam:

- **Valor sempre por `$1`, nunca com `format`.** Montar SQL juntando texto é a
  porta da injeção de SQL.
- **Várias gravações que dependem uma da outra** vão em
  `(pg:with-transaction () ...)`: ou todas valem, ou nenhuma.
- **Servidor longo** (web, fila) não deve abrir conexão a cada pedido: acrescente
  `:pooled-p t` na lista do `with-connection`.
- **Banco em outra máquina**: a senha não vai em claro, mas os dados vão. Exija TLS
  com `:use-ssl :full`, que confere o certificado, e acrescente `"cl+ssl"` ao
  `:depends-on`.
- **Usuário da aplicação** não deve ser superusuário do banco. No `compose.yaml`
  abaixo ele é, por ser o único; num sistema sério, crie um só com as permissões
  necessárias.

Quando o esquema começar a mudar, troque o `preparar` por migrações: arquivos
numerados (`001-criar.sql`, `002-prazo.sql`) e uma tabela que anota quais já
rodaram.

## 8. Testes

**`testes/testes.lisp`**

```lisp
(defpackage #:tarefas.testes
  (:use #:cl #:fiveam)
  (:local-nicknames (#:nucleo #:tarefas.nucleo)
                    (#:banco #:tarefas.banco)))
(in-package #:tarefas.testes)

(def-suite :tarefas)
(in-suite :tarefas)

(test titulo-e-limpo
  (is (string= "comprar pão" (nucleo:validar-titulo "  comprar pão "))))

(test titulo-ruim-e-recusado
  (signals nucleo:titulo-invalido (nucleo:validar-titulo "   "))
  (signals nucleo:titulo-invalido
    (nucleo:validar-titulo (make-string 201 :initial-element #\a))))

(test resumo-mostra-estado
  (is (string= "  7 [x] ler"
               (nucleo:resumo (make-instance 'nucleo:tarefa
                                             :id 7 :titulo "ler" :feita t)))))

(test banco-grava-e-conclui
  (if (uiop:getenvp "PGPASSWORD_FILE")
      (banco:com-banco
        (banco:preparar)
        (postmodern:with-transaction (tx)
          (let* ((malicioso "x'); drop table tarefa; --")
                 (id (banco:adicionar malicioso)))
            (is-true (banco:concluir id))
            (is (string= malicioso
                         (nucleo:tarefa-titulo
                          (find id (banco:listar) :key #'nucleo:tarefa-id))))
            (is-false (banco:concluir -1)))
          (postmodern:abort-transaction tx)))   ; não deixa rastro
      (skip "Sem banco configurado")))
```

No REPL, `(asdf:test-system "tarefas")`. No terminal, com código de saída certo
para CI:

```bash
sbcl --non-interactive --eval '(ql:quickload "tarefas/testes")' \
     --eval '(asdf:test-system "tarefas")'
```

## 9. Gerar um executável

```bash
sbcl --non-interactive --eval '(ql:quickload "tarefas")' \
     --eval '(asdf:make "tarefas")'
./bin/tarefas
```

O arquivo leva o SBCL inteiro junto (uns 80 MB) e roda em outra máquina sem Lisp
instalado, desde que ela tenha o mesmo tipo de processador e uma glibc igual ou mais
nova.

## 10. Docker

Três etapas num só `Dockerfile`: `base` tem o SBCL e as bibliotecas, `repl` é para
desenvolver e `producao` leva **só o executável**.

**`Dockerfile`**

```dockerfile
FROM debian:trixie-slim AS base
RUN apt-get update \
 && apt-get install -y --no-install-recommends sbcl curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*
ARG UID=1000
RUN useradd --uid "$UID" --create-home lisp
USER lisp
WORKDIR /home/lisp

# Versão das bibliotecas fixa, e instalador conferido pelo hash.
ARG QL_DIST=2026-12-26
ARG QL_SHA256=4a7a5c2aebe0716417047854267397e24a44d0cce096127411e9ce9ccfeb2c17
RUN curl --proto '=https' -fsSo ql.lisp https://beta.quicklisp.org/quicklisp.lisp \
 && echo "$QL_SHA256  ql.lisp" | sha256sum -c - \
 && sbcl --non-interactive --load ql.lisp \
      --eval "(quicklisp-quickstart:install :dist-url \"http://beta.quicklisp.org/dist/quicklisp/$QL_DIST/distinfo.txt\")" \
      --eval '(let ((ql-util::*do-not-prompt* t)) (ql:add-to-init-file))' \
 && rm ql.lisp
COPY docker/conferir.sh /usr/local/bin/conferir.sh
RUN sbcl --non-interactive --eval '(ql:quickload "postmodern")' \
 && sh /usr/local/bin/conferir.sh

# Desenvolvimento: REPL. Nunca vai para produção.
FROM base AS repl
COPY docker/repl.lisp /usr/local/share/repl.lisp
RUN sbcl --non-interactive --eval '(ql:quickload (list "slynk" "fiveam"))' \
 && sh /usr/local/bin/conferir.sh
CMD ["sbcl", "--non-interactive", "--load", "/usr/local/share/repl.lisp"]

FROM base AS compilar
COPY --chown=lisp tarefas.asd app/
COPY --chown=lisp src/ app/src/
RUN mkdir app/bin && CL_SOURCE_REGISTRY="$PWD/app//:" sbcl --non-interactive \
      --eval '(asdf:make "tarefas")'

FROM debian:trixie-slim AS producao
ARG UID=1000
RUN useradd --uid "$UID" --no-create-home --shell /usr/sbin/nologin app
COPY --from=compilar /home/lisp/app/bin/tarefas /usr/local/bin/tarefas
USER app
ENTRYPOINT ["tarefas"]
```

**`docker/conferir.sh`**: o Quicklisp baixa por HTTP sem conferir hash. Se algo não
bater, a imagem não é gerada.

```bash
#!/bin/sh
set -eu
cd "$HOME/quicklisp/dists/quicklisp"
base=https://beta.quicklisp.org/dist/quicklisp/$(awk '/^version:/{print $2}' distinfo.txt)
curl --proto '=https' -fsS "$base/releases.txt" | cmp - releases.txt
for a in archives/*; do
  awk -v a="${a##*/}" '$2 ~ "/" a "$" {print $4 "  archives/" a}' releases.txt
done > /tmp/somas
test "$(wc -l < /tmp/somas)" -eq "$(ls archives | wc -l)"
md5sum -c /tmp/somas
rm /tmp/somas
```

**`.dockerignore`**: sem isto, os segredos entrariam na construção.

```text
*
!tarefas.asd
!src/
!docker/
```

**`compose.yaml`**

```yaml
name: tarefas

x-restrito: &restrito
  cap_drop: [ALL]
  security_opt: ["no-new-privileges:true"]
  pids_limit: 200
  mem_limit: 1g

x-banco: &banco
  PGHOST: banco
  PGPASSWORD_FILE: /run/secrets/senha_banco

services:
  banco:
    image: postgres:18-alpine
    environment:
      POSTGRES_USER: tarefas
      POSTGRES_DB: tarefas
      POSTGRES_PASSWORD_FILE: /run/secrets/senha_banco
    secrets: [senha_banco]
    volumes: ["dados:/var/lib/postgresql"]
    networks: [interna]
    security_opt: ["no-new-privileges:true"]
    healthcheck:
      test: ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", "tarefas"]
      interval: 2s
      retries: 30

  app:
    <<: *restrito
    build: {context: ., target: producao, args: {UID: "${UID_LOCAL:-1000}"}}
    profiles: [app]
    environment: *banco
    secrets: [senha_banco]
    networks: [interna]
    read_only: true
    depends_on: {banco: {condition: service_healthy}}

  repl:
    <<: *restrito
    build: {context: ., target: repl, args: {UID: "${UID_LOCAL:-1000}"}}
    profiles: [dev]
    init: true
    environment:
      <<: *banco
      CL_SOURCE_REGISTRY: "${PWD}//:"
    secrets:
      - senha_banco
      - {source: sly, target: /home/lisp/.sly-secret}
    working_dir: ${PWD}
    volumes: ["${PWD}:${PWD}"]
    ports: ["127.0.0.1:4005:4005"]
    networks: [interna, borda]
    depends_on: {banco: {condition: service_healthy}}

networks:
  interna: {internal: true}
  borda: {}

volumes:
  dados: {}

secrets:
  senha_banco: {file: ./segredos/senha_banco}
  sly: {file: "${HOME}/.sly-secret"}
```

Crie a senha e rode:

```bash
mkdir -p segredos docker
(umask 077; openssl rand -hex 32 > segredos/senha_banco)
[ "$(id -u)" = 1000 ] || echo "UID_LOCAL=$(id -u)" >> .env

docker compose build app
docker compose run --rm app adicionar "comprar pão"
docker compose run --rm app listar
```

### O que protege o quê

| Medida | Evita |
|---|---|
| usuário comum, `cap_drop`, `no-new-privileges` | que uma falha no programa vire root |
| `read_only` | que alguém grave um programa no contêiner |
| `mem_limit`, `pids_limit` | que ele derrube a máquina |
| rede `interna`, banco sem `ports` | acesso ao banco de fora |
| segredo em arquivo | senha em `docker inspect`, no Git ou na imagem |
| etapa `producao` só com o executável | compilador, `curl` e REPL à mão do invasor |

Mais três cuidados:

- **`ports: "5432:5432"` abre para a rede inteira**, e o Docker passa por cima do
  `ufw`. Escreva sempre `127.0.0.1:` na frente.
- Nunca monte `/var/run/docker.sock` num contêiner: é dar root na máquina.
- Reconstrua todo mês com `docker compose build --pull`, para receber correções do
  Debian, e procure CVEs com `trivy image tarefas-app`.

`docker compose down` para tudo e mantém os dados. Com `-v`, **apaga o banco**.

## 11. REPL dentro do contêiner, com segurança

> Quem chega ao REPL **executa qualquer código** no contêiner, com acesso ao banco
> e à pasta montada. A porta não pode ficar exposta, nem "só por um minuto".

São três barreiras: a porta só existe em `127.0.0.1`, o SLY exige uma senha e o
acesso de outra máquina passa por SSH.

A senha fica em `~/.sly-secret`. O Emacs a envia sozinho:

```bash
[ -e ~/.sly-secret ] || (umask 077; openssl rand -hex 32 > ~/.sly-secret)
```

**Cuidado:** sem esse arquivo, o SLY aceita qualquer um, sem avisar. Por isso o
script abaixo se recusa a iniciar sem ele.

**`docker/repl.lisp`**

```lisp
(ql:quickload '("slynk" "slynk/mrepl" "slynk/arglists" "slynk/fancy-inspector"
                "slynk/package-fu" "slynk/trace-dialog" "slynk/stickers"
                "slynk/indentation" "slynk/profiler")
              :silent t)

(unless (<= 32 (length (slynk::sly-secret)))
  (format *error-output* "Falta a senha: crie o ~~/.sly-secret~%")
  (uiop:quit 1))

;; Sem isto, uma única senha errada trava o Slynk para todos: a thread que recebe
;; as conexões para no debugger. Aqui ela fecha a conexão e segue atendendo.
(sb-int:encapsulate 'slynk::authenticate-client 'fechar-recusada
  (lambda (autenticar conexao)
    (handler-bind ((error (lambda (e)
                            (declare (ignore e))
                            (close conexao :abort t))))
      (funcall autenticar conexao))))
(sb-int:encapsulate 'slynk::accept-connections 'seguir-atendendo
  (lambda (aceitar &rest argumentos)
    (handler-case (apply aceitar argumentos)
      (error (e)
        (format *error-output* "~&Conexão recusada: ~a~%" e)
        (finish-output *error-output*)
        (sleep 1)))))                    ; atrasa quem tenta adivinhar

;; 0.0.0.0 é dentro do contêiner; quem limita a 127.0.0.1 é o compose.yaml.
(slynk:create-server :interface "0.0.0.0" :port 4005 :dont-close t)
(loop (sleep 3600))
```

### Na sua máquina

```bash
docker compose --profile dev up -d --build repl
```

No Emacs, `M-x sly-connect`, `127.0.0.1`, `4005`. No REPL:

```lisp
(ql:quickload "tarefas/testes")
(asdf:test-system "tarefas")      ; agora com o banco de verdade
```

O projeto é montado **no mesmo caminho** de fora, então `C-c C-c`, `C-c C-k` e
`M-.` funcionam como se fosse local.

### De outra máquina

O contêiner continua ouvindo só no `127.0.0.1` do servidor. Um túnel SSH leva a
porta até você, cifrada:

```bash
ssh -N -L 127.0.0.1:4006:127.0.0.1:4005 usuario@servidor
```

Deixe aberto e use `M-x sly-connect`, `127.0.0.1`, `4006`. O `~/.sly-secret` tem de
ser igual nos dois lados; copie com `scp`. No servidor, use chave SSH e desligue o
login por senha.

**Em produção, não deixe REPL ligado.** A imagem `producao` nem contém o Slynk.
Para investigar, use os logs e reproduza o problema no ambiente de desenvolvimento.

Terminou? `docker compose --profile dev down`.

## 12. Podman

> Esta seção **não foi testada**: não havia Podman na máquina em que o resto foi.

O Podman roda sem um serviço central e sem root, o que já é uma camada a mais de
segurança. O mesmo `Dockerfile` e o mesmo `compose.yaml` servem:

```bash
sudo apt install podman podman-compose
podman compose build app
podman compose run --rm app listar
```

As diferenças:

- **Permissão nos segredos e na pasta montada**: sem root, o seu usuário vira o
  root *do contêiner*, e o usuário `lisp` não consegue ler o que é seu. Acrescente
  `userns_mode: keep-id` nos serviços `app` e `repl` (no `podman run`,
  `--userns=keep-id`).
- **SELinux** (Fedora, RHEL): acrescente `:Z` ao volume do projeto, para que o
  contêiner possa lê-lo.
- **Nome da imagem**: se ele perguntar de onde baixar, escreva por extenso:
  `docker.io/library/postgres:18-alpine`.
- **Subir com a máquina**: use Quadlet (`man podman-systemd.unit`), que transforma
  o contêiner em serviço do systemd.

As regras de `127.0.0.1`, senha e túnel SSH são as mesmas.

## 13. Quando dá erro

| Mensagem | Quase sempre é |
|---|---|
| `The variable X is unbound` | nome errado ou faltou compilar a definição |
| `The function X is undefined` | idem; confira também o pacote no REPL |
| `Symbol "X" not found in the Y package` | o nome não existe nessa biblioteca; procure com `C-c C-d C-a` |
| `The symbol "X" is not external` | falta no `:export` |
| `Component "x" not found` | o ASDF não acha o projeto: seção 5, ou `(ql:register-local-projects)` |
| `NAME-CONFLICT` | dois pacotes com o mesmo nome no `:use`; troque por `:local-nicknames` |
| mudei a macro e nada mudou | recompile também quem a usa: `C-c C-k` |
| está estranho e nada explica | `M-x sly-restart-inferior-lisp`: o REPL guardava algo que não está mais no arquivo |
| `Connection refused` no `sly-connect` | o contêiner não subiu: `docker compose logs repl` |
| `sly-connect` não completa, e o log do `repl` diz `Conexão recusada` | o `~/.sly-secret` falta ou é diferente num dos lados |

O último hábito que vale ouro: **de vez em quando, comece do zero**. Feche o SLY,
abra e rode os testes. O que só funciona no seu REPL ligado há três dias ainda não
funciona.

## Para praticar

1. Acrescente o comando `remover NÚMERO`, começando pelo teste.
2. Dê às tarefas um prazo e mostre as atrasadas.
3. Separe o `validar-titulo` num sistema `utilidades` e use-o como biblioteca.
4. Faça uma API web com o Hunchentoot, reaproveitando `nucleo` e `banco`.

Para se aprofundar: [Practical Common Lisp](https://gigamonkeys.com/book/), de
graça, e o [Common Lisp Cookbook](https://lispcookbook.github.io/cl-cookbook/).
