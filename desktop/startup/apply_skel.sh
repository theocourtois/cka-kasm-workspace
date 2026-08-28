#!/usr/bin/env bash
# Copy the exam skeleton over a home directory. Existing user files are kept,
# only the configuration this image owns is refreshed.
set -euo pipefail

TARGET="${1:-$HOME}"
SKEL=/opt/cka/skel/home

mkdir -p "$TARGET"
cp -a "${SKEL}/." "$TARGET/"

chmod 700 "${TARGET}/.ssh"
chmod 600 "${TARGET}/.ssh/config"
chmod +x "${TARGET}"/Desktop/*.desktop 2>/dev/null || true

# Ubuntu's stock .bashrc does not read ~/.bashrc.d, so wire it in once.
touch "${TARGET}/.bashrc"
if ! grep -q 'CKA workspace shell defaults' "${TARGET}/.bashrc"; then
    cat >> "${TARGET}/.bashrc" <<'SNIP'

# --- CKA workspace shell defaults -------------------------------------------
if [ -d "$HOME/.bashrc.d" ]; then
    for _f in "$HOME"/.bashrc.d/*.sh; do
        [ -r "$_f" ] && . "$_f"
    done
    unset _f
fi
# ----------------------------------------------------------------------------
SNIP
fi
