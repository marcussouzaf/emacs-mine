#!/usr/bin/env bash
# Roda os grupos de teste em paralelo, sem tocar em ~/.emacs.d.
set -uo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
profile="${MINE_GUIX_PROFILE:-$HOME/.guix-extra-profiles/emacs-mine/emacs-mine}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

run() {
    mkdir -p "$work/$1"
    timeout 120 emacs -Q --batch --init-directory "$work/$1" \
        --eval "(setq mine-guix-profile \"$profile\")" \
        --eval "(setq mine-verible-bin \"${MINE_VERIBLE_BIN:-$HOME/.local/share/emacs-mine/verible/bin}\")" \
        -l "$repo/emacs/early-init.el" -l "$repo/emacs/init.el" \
        -l "$repo/tests/mine-tests.el" \
        --eval "(ert-run-tests-batch-and-exit \"$2\")" > "$work/$1.log" 2>&1
}

groups=(security ui lang-c$ 'lang-c\\+\\+' lang-zig lang-systemverilog lang-common-lisp)
pids=()
for i in "${!groups[@]}"; do run "g$i" "^${groups[$i]}" & pids+=($!); done
status=0
for i in "${!groups[@]}"; do
    if wait "${pids[$i]}"; then echo "ok    ${groups[$i]}"
    else status=1; echo "FALHA ${groups[$i]}"; tail -n 60 "$work/g$i.log"; fi
done
exit $status
