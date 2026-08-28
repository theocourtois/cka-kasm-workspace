#!/usr/bin/env bash
# Minimal XFCE session plus Firefox, and nothing else.
#
# The exam desktop offers a terminal, a browser and a text editor. Building on
# top of the Kasm *core* image rather than its full desktop image keeps it that
# way: no VS Code, no Chromium, no mail client to reach for out of habit.
set -euxo pipefail

apt-get update

apt-get install -y --no-install-recommends \
    adwaita-icon-theme \
    dbus-x11 \
    fonts-dejavu-core \
    fonts-liberation \
    libxfce4ui-utils \
    mousepad \
    software-properties-common \
    thunar \
    x11-xserver-utils \
    xdg-utils \
    xfce4-appfinder \
    xfce4-panel \
    xfce4-screenshooter \
    xfce4-session \
    xfce4-settings \
    xfce4-terminal \
    xfconf \
    xfdesktop4 \
    xfwm4

# Ubuntu's `firefox` package is a snap shim, and snaps do not run in a
# container. The Mozilla team PPA ships a real deb, arm64 included.
add-apt-repository -y ppa:mozillateam/ppa

cat > /etc/apt/preferences.d/mozilla-firefox <<'PIN'
Package: *
Pin: release o=LP-PPA-mozillateam
Pin-Priority: 1001
PIN

apt-get update
apt-get install -y --no-install-recommends firefox

# One browser only, so the documentation policy cannot be side-stepped by
# whatever the panel's generic "Web Browser" launcher happens to resolve to.
update-alternatives --set x-www-browser /usr/bin/firefox
update-alternatives --set x-terminal-emulator /usr/bin/xfce4-terminal.wrapper

test -x /usr/bin/startxfce4
firefox --version
