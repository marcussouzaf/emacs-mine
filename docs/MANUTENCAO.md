# Manutenção

São três coisas, atualizadas separadamente:

| O quê | Onde está | Quem define a versão |
|---|---|---|
| Guix (o catálogo) | `~/.config/guix/current` | `guix pull` |
| Emacs | perfil padrão, `~/.guix-profile` | o Guix da hora em que você instala |
| Pacotes do Emacs e ferramentas | `~/.guix-extra-profiles/emacs-mine` | `guix/channels.scm` + `guix/manifest.scm` |

Uma vez por mês está bom. Antecipe se sair correção de segurança: **o Emacs 31.2
corrige CVEs, então atualize quando ele chegar** (`guix show emacs`).

## Rotina mensal

Numa das máquinas:

```bash
cd ~/Documents/projects/mine/emacs-mine     # ajuste ao seu caminho
guix pull                                   # 1. catálogo novo
hash guix
guix upgrade emacs                          # 2. Emacs
guix describe -f channels > guix/channels.scm   # 3. fixa a versão no Git
./install.sh                                # 4. pacotes do Emacs
tests/run.sh                                # 5. confere
git commit -am "Atualiza pacotes" && git push
```

Na outra máquina:

```bash
git pull
guix time-machine -C guix/channels.scm -- install emacs   # mesmo Emacs
./install.sh
```

Reinicie o Emacs depois. `guix pull` baixa bastante coisa e pode demorar.

## Deu problema? Volte

Cada instalação do Guix cria uma geração, e a anterior continua no disco.

```bash
P=~/.guix-extra-profiles/emacs-mine/emacs-mine
guix package -p $P --list-generations
guix package -p $P --roll-back          # pacotes do Emacs
guix package --roll-back                # o próprio Emacs
guix pull --roll-back                   # o catálogo
git revert HEAD                         # a configuração
```

## Pacotes do Emacs

**Adicionar**

1. Procure: `guix search emacs-NOME`
2. Veja os CVEs: `guix lint -c cve emacs-NOME`, e pesquise o nome em
   <https://security-tracker.debian.org>
3. Acrescente `"emacs-NOME"` em `guix/manifest.scm`
4. Rode `./install.sh`
5. Configure num arquivo de `emacs/lisp/` e reinicie o Emacs

**Remover**: apague do `manifest.scm` e da configuração, e rode `./install.sh`.

Não use `M-x package-install`: o pacote ficaria fora do Git e só nesta máquina.

## Verible

É o único que não vem do Guix. Para atualizar, veja o release em
<https://github.com/chipsalliance/verible/releases>, troque `verible_version` e
`verible_sha256` no `install.sh` e rode-o. O SHA-256 aparece ao lado do arquivo
`linux-static-x86_64`.

## Configuração

| Quero mudar | Arquivo em `emacs/lisp/` |
|---|---|
| Tema e fonte | `mine-ui.el` |
| Autocomplete | `mine-completion.el` |
| Árvore, Git, terminal | `mine-files.el` |
| LSP e atalhos de código | `mine-prog.el` |
| Uma linguagem | `mine-lisp.el`, `mine-cc.el`, `mine-zig.el`, `mine-verilog.el` |
| Algo só desta máquina | `~/.emacs.d/local.el` |

O Emacs não abre direito? `emacs --debug-init` mostra o erro e `emacs -Q` abre sem
nenhuma configuração.

## Limpar espaço

As gerações antigas ocupam disco. Apagá-las impede voltar para elas:

```bash
guix package -p ~/.guix-extra-profiles/emacs-mine/emacs-mine --delete-generations=2m
guix package --delete-generations=2m
guix pull --delete-generations=2m
guix gc
```

`2m` mantém os últimos dois meses.

## Resto do sistema

`gcc` e `git` vêm do APT: `sudo apt update && sudo apt upgrade`. O SBCL e o
Quicklisp têm guia próprio, com a [rotina de
atualização](COMMON-LISP.md#rotina-tem-versão-nova). O `zig` e o
`zls` você atualiza à mão, sempre os dois juntos na mesma versão 0.x.
