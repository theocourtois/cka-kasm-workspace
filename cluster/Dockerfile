# syntax=docker/dockerfile:1
#
# Practice cluster node: an Ubuntu box you can `ssh` into, running k3s so the
# workspace has a real API server to talk to.
FROM ubuntu:22.04

ARG K3S_CHANNEL=v1.34
ARG ETCD_VERSION=v3.5.33
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        dnsutils \
        iproute2 \
        iptables \
        iputils-ping \
        jq \
        less \
        locales \
        nano \
        openssh-server \
        procps \
        sudo \
        vim \
    && rm -rf /var/lib/apt/lists/*

# ssh forwards the desktop's locale; generate it so the node shells are quiet.
RUN sed -i 's/^# *en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen en_US.UTF-8

# The k3s installer insists on a process supervisor, which a container does not
# have, so fetch the release binary directly. k3s provides kubectl, crictl and
# ctr as symlinks to itself.
RUN set -eux; \
    case "$(dpkg --print-architecture)" in \
        amd64) suffix="" ;; \
        arm64) suffix="-arm64" ;; \
        *) echo "unsupported architecture" >&2; exit 1 ;; \
    esac; \
    version="$(curl -sf -o /dev/null -w '%{redirect_url}' \
        "https://update.k3s.io/v1-release/channels/${K3S_CHANNEL}" \
        | sed 's|.*/tag/||')"; \
    test -n "$version"; \
    echo "installing k3s ${version}"; \
    curl -sfL -o /usr/local/bin/k3s \
        "https://github.com/k3s-io/k3s/releases/download/$(echo "$version" | sed 's/+/%2B/')/k3s${suffix}"; \
    chmod 0755 /usr/local/bin/k3s; \
    for c in kubectl crictl ctr; do ln -sf /usr/local/bin/k3s "/usr/local/bin/$c"; done; \
    k3s --version

# etcdctl on the control plane is how backup and restore tasks are done during
# the exam, so ship it on every node.
RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    curl -fsSL -o /tmp/etcd.tgz \
        "https://github.com/etcd-io/etcd/releases/download/${ETCD_VERSION}/etcd-${ETCD_VERSION}-linux-${arch}.tar.gz"; \
    tar -xzf /tmp/etcd.tgz -C /tmp; \
    install -m 0755 "/tmp/etcd-${ETCD_VERSION}-linux-${arch}/etcdctl" /usr/local/bin/etcdctl; \
    install -m 0755 "/tmp/etcd-${ETCD_VERSION}-linux-${arch}/etcdutl" /usr/local/bin/etcdutl; \
    rm -rf /tmp/etcd.tgz "/tmp/etcd-${ETCD_VERSION}-linux-${arch}"; \
    etcdctl version

# The exam gives you a `candidate` user with passwordless sudo on every node.
RUN useradd -m -s /bin/bash candidate \
    && echo 'candidate ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/candidate \
    && chmod 0440 /etc/sudoers.d/candidate \
    && mkdir -p /run/sshd \
    && sed -i 's/^#*PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config \
    && sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

# Handy shell defaults on the nodes too.
RUN printf '%s\n' \
    'source <(kubectl completion bash) 2>/dev/null || true' \
    'alias k=kubectl' \
    'complete -o default -F __start_kubectl k 2>/dev/null || true' \
    'export KUBECONFIG=/etc/rancher/k3s/k3s.yaml' \
    'export ETCDCTL_API=3' \
    > /etc/profile.d/kubectl.sh

COPY motd-controlplane /etc/motd-controlplane
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
