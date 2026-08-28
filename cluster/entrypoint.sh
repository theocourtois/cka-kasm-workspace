#!/usr/bin/env bash
# Start sshd, keep the workspace public key in sync, then run k3s in the
# foreground as PID 1's child.
set -euo pipefail

NODE_ROLE="${NODE_ROLE:-agent}"
NODE_NAME="${NODE_NAME:-$(hostname)}"
K3S_TOKEN="${K3S_TOKEN:?K3S_TOKEN must be set for the practice cluster}"

# k3s writes to the kernel log; containers have no /dev/kmsg.
[[ -e /dev/kmsg ]] || ln -s /dev/console /dev/kmsg

# k3s generates a random per-node password on first start and the server
# remembers it. Container filesystems are thrown away on every rebuild while the
# server's database lives in a volume, so a random password means the node is
# refused on the next `docker compose up` with "Node password rejected".
# Deriving it from the cluster token keeps it stable across recreations.
mkdir -p /etc/rancher/node
if [[ ! -s /etc/rancher/node/password ]]; then
    printf '%s' "${K3S_TOKEN}-${NODE_NAME}" \
        | sha256sum | cut -d' ' -f1 > /etc/rancher/node/password
    chmod 0600 /etc/rancher/node/password
fi

ssh-keygen -A >/dev/null 2>&1 || true
mkdir -p /run/sshd
/usr/sbin/sshd

# The desktop generates its key on first start, which may happen after the
# nodes are up, so keep re-reading the shared volume.
sync_keys() {
    while true; do
        if [[ -r /ssh-keys/authorized_keys ]]; then
            install -d -m 0700 -o candidate -g candidate /home/candidate/.ssh
            install -m 0600 -o candidate -g candidate \
                /ssh-keys/authorized_keys /home/candidate/.ssh/authorized_keys
            install -d -m 0700 /root/.ssh
            install -m 0600 /ssh-keys/authorized_keys /root/.ssh/authorized_keys
        fi
        sleep 5
    done
}
sync_keys &

case "$NODE_ROLE" in
    server)
        cp /etc/motd-controlplane /etc/motd
        mkdir -p /kubeconfig
        exec k3s server \
            --cluster-init \
            --node-name "$NODE_NAME" \
            --tls-san controlplane \
            --tls-san 127.0.0.1 \
            --disable traefik \
            --disable metrics-server \
            --write-kubeconfig /kubeconfig/config \
            --write-kubeconfig-mode 644 \
            "$@"
        ;;
    agent)
        exec k3s agent \
            --node-name "$NODE_NAME" \
            "$@"
        ;;
    *)
        echo "NODE_ROLE must be 'server' or 'agent', got '${NODE_ROLE}'" >&2
        exit 2
        ;;
esac
