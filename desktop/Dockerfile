# syntax=docker/dockerfile:1
#
# CKA exam-like Linux desktop, delivered over the browser by KasmVNC.
#
# Built on the Kasm *core* image, not its ubuntu-jammy-desktop image: the latter
# ships VS Code, Chromium, Thunderbird, GIMP, Telegram and more, none of which
# exist on the exam desktop. Starting from core and adding only XFCE, a
# terminal, an editor and Firefox keeps the environment honest - and the image
# roughly a third of the size.
ARG KASM_VERSION=1.16.0
FROM kasmweb/core-ubuntu-jammy:${KASM_VERSION}

USER root

# Kubernetes minor version stream used for kubectl (pkgs.k8s.io channel).
# Keep this aligned with the version announced on the current CKA exam page.
ARG K8S_MINOR=v1.34
ARG HELM_VERSION=v3.16.4
ARG YQ_VERSION=v4.44.6
ARG ETCD_VERSION=v3.5.33

ENV DEBIAN_FRONTEND=noninteractive

# Kasm convention: build-time user customisation is written into the default
# profile, which is copied into the real home directory on first start.
ENV HOME=/home/kasm-default-profile
WORKDIR $HOME

COPY install/ /opt/cka/install/
RUN chmod +x /opt/cka/install/*.sh \
    && /opt/cka/install/05_desktop_environment.sh \
    && /opt/cka/install/10_base_packages.sh \
    && /opt/cka/install/20_kubernetes_tools.sh \
    && /opt/cka/install/30_desktop_tweaks.sh \
    && rm -rf /var/lib/apt/lists/*

# Exam-like shell / editor / terminal configuration, kept in a skeleton that is
# re-applied on every container start so the workspace is always reproducible.
COPY skel/ /opt/cka/skel/
COPY firefox/ /opt/cka/firefox/
COPY startup/ /opt/cka/startup/
RUN chmod +x /opt/cka/startup/*.sh /opt/cka/skel/usr-local-bin/* \
    && cp /opt/cka/skel/usr-local-bin/* /usr/local/bin/ \
    && rm -rf /opt/cka/skel/usr-local-bin \
    && chmod -R a+rX /opt/cka/skel /opt/cka/firefox /opt/cka/startup

# Firefox reads enterprise policies from /etc/firefox/policies. Drop any policy
# file shipped next to the binary so ours is the only one in effect, and let the
# unprivileged desktop user swap the policy at runtime.
RUN for d in /usr/lib/firefox /usr/lib/firefox-esr /opt/firefox /usr/lib64/firefox; do \
        rm -f "$d/distribution/policies.json"; \
    done; \
    mkdir -p /etc/firefox/policies \
    && cp /opt/cka/firefox/policies.docs-only.json /etc/firefox/policies/policies.json \
    && chown -R 1000:0 /etc/firefox/policies

# vnc_startup.sh starts the XFCE session itself when START_XFCE4=1, and runs
# custom_startup.sh alongside it to prepare the environment.
RUN cp /opt/cka/startup/custom_startup.sh "$STARTUPDIR/custom_startup.sh" \
    && chmod +x "$STARTUPDIR/custom_startup.sh"

# Seed the default profile so a brand new home directory already looks like the
# exam desktop.
RUN /opt/cka/startup/apply_skel.sh /home/kasm-default-profile \
    && chown -R 1000:0 /home/kasm-default-profile

ENV HOME=/home/kasm-user
WORKDIR $HOME
RUN /opt/cka/startup/apply_skel.sh /home/kasm-user \
    && chown -R 1000:0 /home/kasm-user

# Mount point for the key exchange volume. Docker seeds an empty named volume
# from the image, ownership included, so the unprivileged desktop user can
# publish its public key to the cluster nodes.
RUN mkdir -p /ssh-keys /cluster-kubeconfig \
    && chown 1000:0 /ssh-keys \
    && chmod 0775 /ssh-keys

ENV START_XFCE4=1 \
    CKA_DOCS_LOCKDOWN=true \
    CKA_KUBECONFIG_SOURCE=/cluster-kubeconfig/config \
    CKA_CONTROL_PLANE_HOST=controlplane

EXPOSE 6901

USER 1000
