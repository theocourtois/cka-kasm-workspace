# CKA Kasm Workspace

[![Validate](https://github.com/theocourtois/cka-kasm-workspace/actions/workflows/validate.yml/badge.svg)](https://github.com/theocourtois/cka-kasm-workspace/actions/workflows/validate.yml)
[![Build images](https://github.com/theocourtois/cka-kasm-workspace/actions/workflows/build-images.yml/badge.svg)](https://github.com/theocourtois/cka-kasm-workspace/actions/workflows/build-images.yml)

A containerised Linux desktop that mirrors the environment you get during the
**Certified Kubernetes Administrator** exam, delivered to your browser through
KasmVNC. It exists so the exam environment itself stops being a surprise: the
same window manager, the same terminal, the same editor defaults, the same
`k` alias, the same documentation-only browser.

There is no question bank and no scoring here — this is a workspace, not a
simulator. Bring your own exercises.

## What you get

| Piece | Detail |
| --- | --- |
| Desktop | XFCE over KasmVNC, reachable at `https://localhost:6901` |
| Apps | a terminal, Firefox, a text editor, a file manager — and nothing else |
| Terminal | `xfce4-terminal`, unlimited scrollback, `tmux` available |
| Editors | `vim` with the exam's 2-space YAML defaults, `nano`, a Notepad (mousepad) |
| Kubernetes tooling | `kubectl` (+ `k` alias and completion), `helm`, `etcdctl` / `etcdutl` 3.5, `jq`, `yq` |
| Shell | prompt reads `candidate@base`, completion wired for `k` |
| Browser | Firefox locked to the URLs allowed during the exam |
| Practice cluster | optional 3-node k3s cluster you reach with `ssh controlplane` / `ssh node01` |

## Requirements

- Docker Engine 24+ with Compose v2 (`cgroup: host` needs Compose 2.15+)
- Network access to GitHub Container Registry (GHCR)
- ~7 GB free disk (desktop image ~3.9 GB, node image ~0.5 GB), 4 GB RAM for the
  desktop alone, 6-8 GB with the cluster

## Quick start

```bash
cp .env.example .env          # replace both placeholder secrets first
make pull                     # pulls the images built by GitHub Actions
make up
```

Open **https://localhost:6901** and accept the self-signed certificate.

- user: `kasm_user`
- password: the value of `VNC_PW`

Inside the desktop, `cka-info` prints a reminder of everything that is
available.

The desktop and cluster images are published at:

```text
ghcr.io/theocourtois/cka-kasm-workspace/desktop:latest
ghcr.io/theocourtois/cka-kasm-workspace/node:latest
```

There is no local image build in this repository. `make build` dispatches the
GitHub Actions workflow; normal pushes to `main` and version tags trigger it
automatically. Pull requests build without publishing images.

### With the practice cluster

```bash
make up-cluster
```

Then, in the desktop terminal:

```bash
cka-kubeconfig      # imports the cluster and creates the k8s / k8s-c1 / k8s-c2 contexts
kubectl get nodes
ssh controlplane    # then: sudo -i
```

The first `kubectl get nodes` may need a minute while the agents register.

## Exam-realistic details

**The prompt.** The exam drops you on a base node as user `candidate` and every
task tells you which cluster and which node to work on. The prompt here reads
`candidate@base` for that reason. (The underlying Kasm account is still
`kasm-user`, which is what `whoami` reports — renaming it would break the Kasm
startup scripts.)

**Contexts.** Real tasks start with `kubectl config use-context <name>`.
`cka-kubeconfig` creates three contexts against the practice cluster so that
switching becomes reflex.

**Node access.** `ssh <node>` followed by `sudo -i` is how you reach a node's
kubelet, container runtime and etcd. The practice nodes accept the desktop's
SSH key as user `candidate`, with passwordless sudo, exactly like the exam.
`kubectl`, `crictl` and `etcdctl` are installed on every node.

**etcd backup.** `ssh controlplane` prints the certificate paths in its login
banner, and the snapshot works for real:

```bash
ssh controlplane
sudo ETCDCTL_API=3 etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/var/lib/rancher/k3s/server/tls/etcd/server-ca.crt \
  --cert=/var/lib/rancher/k3s/server/tls/etcd/client.crt \
  --key=/var/lib/rancher/k3s/server/tls/etcd/client.key \
  snapshot save /tmp/etcd-backup.db
```

On a kubeadm cluster the same certificates live under `/etc/kubernetes/pki/etcd/`,
which is the path the exam expects — the flags are what you are practising here.

**Nothing to fall back on.** The image is built on Kasm's *core* image rather
than its ready-made desktop image, which ships VS Code, Chromium, Sublime Text,
Thunderbird, GIMP, VLC and Telegram. None of those exist on the exam desktop,
and Chromium in particular would have made the documentation lockdown pointless:
the panel's generic "Web Browser" launcher resolved to it. Here the only browser
is Firefox, and the only editors are vim, nano and a plain notepad — the same
constraint you will be working under.

**Documentation.** Firefox enforces an allow list built from the URLs the CNCF
handbook permits: `kubernetes.io`, `helm.sh/docs`, and the `kubernetes` /
`kubernetes-sigs` GitHub organisations. Anything else is blocked, which is the
whole point — you learn to find answers where you will actually be allowed to
look. The exam also limits you to **one** extra browser tab; that part is on
your own discipline.

Toggle it when you are not rehearsing:

```bash
cka-docs off      # unrestricted
cka-docs on       # exam allow list
cka-docs status
```

Or set `CKA_DOCS_LOCKDOWN=false` in `.env` before starting.

**Copy and paste.** The Kasm session has its own clipboard panel (the arrow on
the left edge of the browser window). The exam's remote desktop behaves the
same way, so practising the panel workflow is worth a few minutes.

## Shell defaults

`~/.bashrc.d/00-cka-exam.sh` holds what the exam image really provides:
`kubectl` completion, `alias k=kubectl`, `complete -F __start_kubectl k`,
`EDITOR=vim`.

`~/.bashrc.d/50-cka-extras.sh` holds the shortcuts most candidates add
themselves in the first minute (`$do`, `$now`, `kn`, `kc`). It is a separate
file so you can delete it if you want to practise without them:

```bash
rm ~/.bashrc.d/50-cka-extras.sh
```

`cka-reset-home` re-applies the whole skeleton if you break something.

## Versions

The Kubernetes version is a build argument in both images. Update the defaults
in `desktop/Dockerfile` and `cluster/Dockerfile`, or run `make build` and use
the workflow's manual inputs. The build happens on GitHub-hosted runners.

## What this is not

The practice cluster is **k3s**, not `kubeadm`. It gives you a real API server,
three real nodes, real `ssh` + `sudo` workflows, a working CNI and embedded
etcd. It does not reproduce `kubeadm upgrade`, the `/etc/kubernetes/manifests`
static pods or the kubelet config layout of a `kubeadm` cluster. For those
specific objectives use a `kubeadm` lab (VMs or a hosted playground); come back
here for the muscle memory of the desktop itself.

## Persistence and cleanup

`/home/kasm-user` lives in the `desktop-home` volume, so your files and shell
history survive restarts. The exam configuration is re-applied on every start,
so edits to `~/.vimrc` or `~/.bashrc.d/*` are overwritten — put personal
customisation elsewhere.

```bash
make down     # stop, keep volumes
make clean    # stop and delete volumes, including your home directory
```

## Troubleshooting

**`ssh controlplane` says "Permission denied (publickey)"** and the desktop log
(`docker compose logs desktop`) warns that `/ssh-keys` is not writable. The
volume was created by an older build and is owned by root. Recreate it:

```bash
docker compose --profile cluster down
docker volume rm cka-kasm-workspace_ssh-keys
docker compose --profile cluster up -d
```

**A node stays `NotReady` or pods stay `Pending` on it.** Check
`docker logs cka-node01` for `Node password rejected`. That means the node
identity in the server database no longer matches the node; the node password
is derived from `K3S_TOKEN`, so changing the token after the first start
requires wiping the cluster state with `make clean`.

**The desktop starts but the cluster was not picked up.** The desktop imports
the kubeconfig at start-up only. If you started the cluster afterwards, run
`cka-kubeconfig` in the terminal.

## Apple Silicon

The published images contain both `linux/amd64` and `linux/arm64` variants, so
Docker pulls the native image on Apple Silicon. If your Docker cannot pull the
base image for your platform, set `platform: linux/amd64` on the relevant
Compose service and expect emulation to be slow.

## Safety and scope

- `.env` is ignored and the repository contains no credentials. Use unique
  local values for `VNC_PW` and `K3S_TOKEN`.
- The desktop and Kubernetes API ports bind to `127.0.0.1` by default; do not
  expose them to an untrusted network.
- The practice nodes deliberately use `privileged: true`, passwordless sudo
  and a shared SSH key to reproduce exam workflows. This is an isolated
  learning lab, not a production Kubernetes configuration.
- GitHub Actions uses read-only source access by default, publishes only from
  trusted repository events, and attaches image SBOM/provenance metadata.

## Layout

```
docker-compose.yml       remote images + optional 3 node practice cluster
desktop/
  Dockerfile             Kasm core + minimal XFCE + Kubernetes tooling
  install/               desktop environment, CLI packages, Kubernetes tools
  skel/home/             exam shell, vim, tmux, ssh, terminal, desktop icons
  skel/usr-local-bin/    cka-info, cka-kubeconfig, cka-docs, cka-reset-home
  firefox/               enterprise policies (locked down / open)
  startup/               skeleton refresh + Kasm startup chaining
cluster/
  Dockerfile             Ubuntu node with sshd and k3s
  entrypoint.sh          sshd, key sync, k3s server or agent
```
