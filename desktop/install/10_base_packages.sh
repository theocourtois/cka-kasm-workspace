#!/usr/bin/env bash
# Command line utilities that are present on the CKA exam terminal.
set -euxo pipefail

# Ubuntu container images exclude man pages via a dpkg filter. Drop it so the
# packages installed below ship their documentation, like a real machine.
rm -f /etc/dpkg/dpkg.cfg.d/excludes

apt-get update

apt-get install -y --no-install-recommends \
    bash-completion \
    ca-certificates \
    curl \
    dnsutils \
    file \
    gnupg \
    git \
    iproute2 \
    iputils-ping \
    jq \
    less \
    lsof \
    man-db \
    manpages \
    nano \
    netcat-openbsd \
    openssh-client \
    procps \
    psmisc \
    rsync \
    socat \
    sudo \
    tcpdump \
    tmux \
    tree \
    unzip \
    vim \
    wget

mandb -q 2>/dev/null || true
