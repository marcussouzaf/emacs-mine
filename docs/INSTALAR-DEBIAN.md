# Instalar no Debian 13

Já tem Guix e Emacs 31? Vá direto ao passo 4.

## 1. Programas do sistema

```bash
sudo apt update
sudo apt install git curl wget gpg xz-utils build-essential sbcl ripgrep wl-clipboard
```

## 2. Guix

O Debian 13 não traz o Guix no APT. Use o instalador oficial, que confere a
assinatura do que baixa:

```bash
cd /tmp
wget https://guix.gnu.org/install.sh -O guix-install.sh
less guix-install.sh          # leia antes: ele roda como root
sudo bash guix-install.sh
```

Aceite quando ele perguntar sobre autorizar os *build farms*; sem isso, tudo é
compilado na sua máquina e leva horas. Depois **saia da sessão e entre de novo**.

## 3. Zig e zls

Não estão no APT. Baixe os dois na mesma versão 0.x e deixe-os no `PATH`:
<https://ziglang.org/download> e <https://github.com/zigtools/zls/releases>.
Confira o SHA-256 ou a assinatura publicados junto. Pode pular se não usa Zig.

## 4. Esta configuração

```bash
git clone https://github.com/marcussouzaf/emacs-mine.git
cd emacs-mine
guix time-machine -C guix/channels.scm -- install emacs
hash -r
emacs --version               # tem de ser 31 ou mais novo
./install.sh
tests/run.sh                  # tudo "ok"?
```

O primeiro `time-machine` demora: ele prepara a versão exata do Guix.

O `git clone` por HTTPS basta para usar. Para enviar mudanças dali, configure uma
chave SSH no GitHub e o autor deste repositório:

```bash
git remote set-url origin git@github.com:marcussouzaf/emacs-mine.git
git config user.name  "Marcus"
git config user.email "SEU-ENDEREÇO@users.noreply.github.com"
```

## 5. SBCL novo e Quicklisp (opcional)

O `sbcl` do passo 1 já funciona no Emacs, mas é antigo. Para a versão atual e as
bibliotecas, siga [COMMON-LISP.md](COMMON-LISP.md). Mantenha o do APT: é ele que
compila o novo.

## Já existe um Emacs lá?

Nada é apagado.

| O que existe | O que acontece |
|---|---|
| `~/.emacs.d/init.el`, `early-init.el` | vão para `~/.emacs.d/backup-<data>/` |
| `~/.emacs`, `~/.emacs.el` | também: teriam prioridade sobre esta configuração |
| Resto do `~/.emacs.d` (`custom.el`, histórico, `elpa/`) | fica onde está |
| `~/.config/emacs` | fica intacto, mas deixa de ser lido |
| Emacs 30 do APT | pode ficar; o do Guix vem antes no `PATH` |

Pacotes antigos em `~/.emacs.d/elpa` não são mais carregados. Já o `custom.el`
antigo **é** lido: se algo ficar estranho, renomeie-o e teste.

### Voltar para a configuração antiga

```bash
cd ~/.emacs.d
rm init.el early-init.el      # são só os links
cp -a backup-<data>/. .       # se havia ~/.emacs, mova-o de volta para ~/
```

## Já instalado: só atualizar

```bash
git pull
./install.sh
```

## Problemas

| Sintoma | Solução |
|---|---|
| `emacs --version` mostra 30 | saia da sessão e entre de novo; confira com `type -a emacs` |
| `guix: command not found` | idem |
| "Pacotes ausentes" ao abrir | rode `./install.sh` |
| Ícones viram quadradinhos | instale a FiraCode Nerd Font (<https://www.nerdfonts.com>) em `~/.local/share/fonts` e rode `fc-cache -f` |
| LSP não liga | `C-c t` no projeto |
