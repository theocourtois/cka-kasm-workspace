#!/usr/bin/env bash
# kubectl, helm and the small YAML helpers used during the exam.
set -euxo pipefail

: "${K8S_MINOR:=v1.34}"
: "${HELM_VERSION:=v3.16.4}"
: "${YQ_VERSION:=v4.44.6}"
: "${ETCD_VERSION:=v3.5.33}"
# amd64 / arm64, and both match the Go arch names used by the releases.
ARCH="$(dpkg --print-architecture)"

install -d -m 0755 /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/Release.key" \
    | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
chmod 0644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/ /" \
    > /etc/apt/sources.list.d/kubernetes.list

apt-get update
apt-get install -y --no-install-recommends kubectl

# helm
curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-${ARCH}.tar.gz" -o /tmp/helm.tgz
tar -xzf /tmp/helm.tgz -C /tmp
install -m 0755 "/tmp/linux-${ARCH}/helm" /usr/local/bin/helm
rm -rf /tmp/helm.tgz "/tmp/linux-${ARCH}"

# yq
curl -fsSL "https://github.com/mikefarah/yq/releases/download/${YQ_VERSION}/yq_linux_${ARCH}" \
    -o /usr/local/bin/yq
chmod 0755 /usr/local/bin/yq

# System wide completion, exactly like the exam image.
kubectl completion bash > /etc/bash_completion.d/kubectl
helm completion bash    > /etc/bash_completion.d/helm

# etcdctl / etcdutl: the jammy package is stuck on 3.3, the exam clusters run
# 3.5, and the API differs enough to matter for snapshot tasks.
curl -fsSL "https://github.com/etcd-io/etcd/releases/download/${ETCD_VERSION}/etcd-${ETCD_VERSION}-linux-${ARCH}.tar.gz" \
    -o /tmp/etcd.tgz
tar -xzf /tmp/etcd.tgz -C /tmp
install -m 0755 "/tmp/etcd-${ETCD_VERSION}-linux-${ARCH}/etcdctl" /usr/local/bin/etcdctl
install -m 0755 "/tmp/etcd-${ETCD_VERSION}-linux-${ARCH}/etcdutl" /usr/local/bin/etcdutl
rm -rf /tmp/etcd.tgz "/tmp/etcd-${ETCD_VERSION}-linux-${ARCH}"

kubectl version --client=true
helm version --short
yq --version
etcdctl version
