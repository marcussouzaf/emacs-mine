#!/usr/bin/env bash
# Instala os pacotes num perfil Guix separado e cria os links da configuração.
# Não usa sudo. Pode rodar quantas vezes quiser.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
profile_dir="$HOME/.guix-extra-profiles/emacs-mine"
target="$HOME/.emacs.d"

command -v guix  >/dev/null || { echo "Falta o Guix: https://guix.gnu.org" >&2; exit 1; }
if ! emacs -Q --batch --eval '(kill-emacs (if (< emacs-major-version 31) 1 0))' 2>/dev/null; then
    # O Debian 13 traz o Emacs 30; aqui usamos o do Guix, igual nas duas máquinas.
    echo "Falta o Emacs 31 ou mais novo. Instale com:" >&2
    echo "  guix time-machine -C '$repo/guix/channels.scm' -- install emacs" >&2
    exit 1
fi

echo "==> Pacotes"
mkdir -p "$profile_dir"
pinned="$(grep -oE '"[0-9a-f]{40}"' "$repo/guix/channels.scm" | head -n1)"
if guix describe -f channels | grep -q "$pinned"; then
    guix=(guix)
else
    guix=(guix time-machine -C "$repo/guix/channels.scm" --)
fi
"${guix[@]}" package -p "$profile_dir/emacs-mine" -m "$repo/guix/manifest.scm"
# O Emacs compara esta cópia para avisar quando um git pull mudar os pacotes.
cat "$repo/guix/channels.scm" "$repo/guix/manifest.scm" > "$profile_dir/installed.scm"

echo "==> Verible (LSP de SystemVerilog, release oficial da CHIPS Alliance)"
verible_version="v0.0-4318-g18044dc8"
verible_sha256="b8a949679a10ee2f469c2966e251ff9e39c738938897691e92cbdedc89f7e88d"
verible_dir="$HOME/.local/share/emacs-mine/verible"
if [[ "$(uname -m)" != x86_64 ]]; then
    echo "Pulado: só há hash registrado para x86_64." >&2
elif [[ "$(cat "$verible_dir/VERSION" 2>/dev/null || true)" != "$verible_version" ]]; then
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    curl --proto '=https' --tlsv1.2 -fsSL -o "$tmp/verible.tar.gz" \
        "https://github.com/chipsalliance/verible/releases/download/$verible_version/verible-$verible_version-linux-static-x86_64.tar.gz"
    # Hash diferente do registrado aborta a instalação.
    echo "$verible_sha256  $tmp/verible.tar.gz" | sha256sum -c -
    mkdir "$tmp/out"
    tar -xzf "$tmp/verible.tar.gz" -C "$tmp/out" --strip-components=1 --no-same-owner
    mkdir -p "$verible_dir/bin"
    install -m 755 "$tmp"/out/bin/verible-verilog-{ls,lint,format,syntax} "$verible_dir/bin/"
    echo "$verible_version" > "$verible_dir/VERSION"
fi

echo "==> Links"
mkdir -p "$target"
backup="$target/backup-$(date +%Y%m%d-%H%M%S)"
for file in early-init.el init.el; do
    src="$repo/emacs/$file"
    dst="$target/$file"
    # Um arquivo que não seja nosso link vai para o backup, nunca é apagado.
    if [[ -e "$dst" || -L "$dst" ]] && [[ "$(readlink -f "$dst")" != "$src" ]]; then
        mkdir -p "$backup"
        mv -v "$dst" "$backup/"
    fi
    ln -sfv "$src" "$dst"
done

# Se existirem, estes teriam prioridade sobre ~/.emacs.d/init.el.
for old in "$HOME/.emacs" "$HOME/.emacs.el" "$HOME/.emacs.elc"; do
    if [[ -e "$old" || -L "$old" ]]; then
        mkdir -p "$backup"
        mv -v "$old" "$backup/"
    fi
done

echo "==> Programas do sistema"
for program in gcc g++ sbcl zig zls git rg; do
    command -v "$program" >/dev/null || echo "  ausente: $program (veja o README)"
done

echo "Pronto. Abra com: emacs"
