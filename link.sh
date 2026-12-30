#!/bin/bash

set -eu

SCRIPT_DIR=$(dirname $(realpath $0))
cd "${SCRIPT_DIR}"
for f in .??*; do
    [[ "$f" != ".gitconfig" && "$f" =~ ^\.git.* ]] && continue
    [[ "$f" == ".config" ]] && continue
    ln -snfv "${SCRIPT_DIR}/${f}" "${HOME}/${f}"
done

mkdir -p ~/.config
cd "${SCRIPT_DIR}/.config"
for f in *; do
    rm -rf "${HOME}/.config/$f"
    ln -sfv "${SCRIPT_DIR}/.config/${f}" "${HOME}/.config/${f}"
done

ln -sfv "${SCRIPT_DIR}/submodules/rofi-power-menu/rofi-power-menu" ~/.config/i3/scripts/rofi-power-menu

# Per-machine files live in hosts/$(hostname), at the same paths as under $HOME (etc/ is copied by install.sh)
HOST_DIR="${SCRIPT_DIR}/hosts/$(hostname)"
if [[ -d "${HOST_DIR}" ]]; then
    cd "${HOST_DIR}"
    find . -path ./etc -prune -o -type f -printf '%P\n' | while read -r f; do
        mkdir -p "${HOME}/$(dirname "${f}")"
        ln -snfv "${HOST_DIR}/${f}" "${HOME}/${f}"
    done
fi

mkdir -p ~/.local/bin
cd "${SCRIPT_DIR}/scripts"
for f in *; do
    ln -sfv "${SCRIPT_DIR}/scripts/${f}" "${HOME}/.local/bin/${f}"
done
