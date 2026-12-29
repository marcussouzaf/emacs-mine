# emacs-mine

Emacs 31 para **Common Lisp, C, C++, Zig e Verilog/SystemVerilog**, com
autocomplete, linter, árvore de arquivos e tema. Os atalhos clássicos do Emacs
continuam onde sempre estiveram.

- [docs/INSTALAR-DEBIAN.md](docs/INSTALAR-DEBIAN.md): do zero, ou onde já existe um Emacs
- [docs/ATALHOS.md](docs/ATALHOS.md): como usar no dia a dia
- [docs/EMACS-LISP.md](docs/EMACS-LISP.md): aprender Emacs Lisp, customizar e criar seus comandos
- [docs/COMMON-LISP.md](docs/COMMON-LISP.md): instalar e atualizar SBCL e Quicklisp
- [docs/COMMON-LISP-TUTORIAL.md](docs/COMMON-LISP-TUTORIAL.md): programar em Common Lisp, com projeto, Postgres e contêiner
- [docs/MANUTENCAO.md](docs/MANUTENCAO.md): atualizar Guix, Emacs e pacotes
- [docs/SEGURANCA.md](docs/SEGURANCA.md): de onde vem cada coisa e quais CVEs foram tratados

## Instalar

Feito para WSL2 e Debian 13. Não usa `sudo`.

```bash
git clone <este repositório> && cd emacs-mine
./install.sh
emacs
```

O `install.sh`:

1. instala os pacotes num perfil Guix **separado** (`~/.guix-extra-profiles/emacs-mine`);
2. baixa o Verible e confere o SHA-256;
3. cria os links `~/.emacs.d/init.el` e `~/.emacs.d/early-init.el` para este
   repositório. O que já existir ali, ou em `~/.emacs`, vai para
   `~/.emacs.d/backup-<data>/`.

Como são links, editar aqui já muda o Emacs. Basta reiniciá-lo.

### O que precisa existir antes

| Programa | WSL2 (Ubuntu) / Debian 13 |
|---|---|
| Guix | <https://guix.gnu.org> |
| Emacs 31 | `guix time-machine -C guix/channels.scm -- install emacs` |
| gcc, g++, sbcl, git, ripgrep | `sudo apt install build-essential sbcl git ripgrep` |
| SBCL novo e Quicklisp (opcional) | [docs/COMMON-LISP.md](docs/COMMON-LISP.md); o SBCL do APT já basta para o Emacs |
| zig e zls (mesma versão 0.x) | <https://ziglang.org/download> e <https://github.com/zigtools/zls/releases> |
| Clipboard em `emacs -nw` | `sudo apt install wl-clipboard` |
| Fonte | FiraCode Nerd Font (ícones); sem ela, usa outra fonte mono |

## Duas máquinas sem uma atrapalhar a outra

`guix/channels.scm` fixa o commit exato do Guix, então as duas máquinas recebem
as mesmas versões. Um `guix pull` ou `apt upgrade` em uma não muda a outra nem
os pacotes deste Emacs.

| Vai para o Git (igual nas duas) | Fica só na máquina |
|---|---|
| `emacs/`, `guix/`, `docs/`, `tests/` | `~/.emacs.d/custom.el`: projetos confiáveis e `M-x customize` |
| | `~/.emacs.d/local.el`: opcional, ajustes seus (fonte, por exemplo) |
| | histórico, backups e auto-save |

O que é do WSL só liga dentro do WSL. Para sincronizar: `git pull`. Se a lista de
pacotes mudou, o Emacs avisa para rodar `./install.sh`.

Para atualizar versões ou voltar atrás, veja [docs/MANUTENCAO.md](docs/MANUTENCAO.md).

## O que vem

| | |
|---|---|
| Common Lisp | SLY (REPL, debugger, inspector) + Paredit |
| C / C++ | clangd + clang-tidy + tree-sitter |
| Zig | zls + `zig fmt` ao salvar |
| Verilog / SystemVerilog | verilog-mode + Verible (LSP) + Verilator (linter) |
| Clojure | CIDER, trazido da configuração anterior |
| Autocomplete | Corfu + Cape; no minibuffer, Vertico + Orderless + Consult |
| Árvore de arquivos | dired-sidebar, que é o próprio Dired |
| Git / terminal / debugger | Magit / Eat / Dape com LLDB |
| Tema | `ef-dream` (escuro) e `ef-day` (claro); `F5` alterna |

## Limites conhecidos

- **SystemVerilog**: o Verible faz lint, formatação e navegação, mas não tem
  autocomplete semântico. A completion vem das palavras-chave do `verilog-mode`
  e das palavras dos buffers abertos.
- **Common Lisp** não tem linter separado: os avisos são os do compilador do
  SBCL, com `C-c C-k`.
- **C/C++**: em projetos com vários arquivos, gere o `compile_commands.json`
  (`bear -- make` ou `cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON`).

- **clang-tidy**: para regras mais rígidas, copie `templates/clang-tidy` para a raiz
  do projeto como `.clang-tidy`.
- Testado no WSL2; o Debian 13 usa os mesmos arquivos, mas ainda não foi testado.

## Testes

`tests/run.sh` testa as proteções e cada linguagem, sem tocar no seu `~/.emacs.d`.
