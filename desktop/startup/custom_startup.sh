#!/usr/bin/env bash
# Prepare the exam-like environment. The XFCE session is started separately by
# vnc_startup.sh (START_XFCE4=1); this script only sets things up and then
# stays alive, because Kasm restarts a custom startup script that exits.
set -uo pipefail

log() { echo "[cka-workspace] $*"; }

# 1. Refresh the exam configuration in the (possibly persisted) home directory.
/opt/cka/startup/apply_skel.sh "$HOME" || log "skeleton refresh failed"

# 2. SSH identity used to reach the practice cluster nodes.
if [[ ! -f "${HOME}/.ssh/id_ed25519" ]]; then
    ssh-keygen -t ed25519 -N '' -C 'candidate@cka-desktop' \
        -f "${HOME}/.ssh/id_ed25519" >/dev/null
    log "generated ssh key"
fi
if [[ -w /ssh-keys ]]; then
    cp "${HOME}/.ssh/id_ed25519.pub" /ssh-keys/authorized_keys
    chmod 644 /ssh-keys/authorized_keys
    log "published public key to the cluster nodes"
elif [[ -d /ssh-keys ]]; then
    log "WARNING: /ssh-keys is not writable, 'ssh <node>' will be refused."
    log "WARNING: the volume predates this image; recreate it with:"
    log "WARNING:   docker compose --profile cluster down && docker volume rm cka-kasm-workspace_ssh-keys"
fi

# 3. Firefox documentation lockdown.
case "${CKA_DOCS_LOCKDOWN:-true}" in
    false|0|no) cka-docs off >/dev/null 2>&1 || log "could not relax firefox policy" ;;
    *)          cka-docs on  >/dev/null 2>&1 || log "could not apply firefox policy" ;;
esac

# 4. Pick up the practice cluster if it is running. Never fatal: the desktop is
#    useful on its own.
if [[ -r "${CKA_KUBECONFIG_SOURCE:-/cluster-kubeconfig/config}" ]]; then
    cka-kubeconfig >/dev/null 2>&1 && log "cluster kubeconfig imported" \
        || log "cluster kubeconfig not ready yet, run cka-kubeconfig later"
fi

# 5. Nothing left to do. Block: Kasm's supervisor treats an exiting custom
#    startup script as a crash and runs it again.
log "environment ready"
exec sleep infinity
