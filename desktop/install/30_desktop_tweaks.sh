#!/usr/bin/env bash
# No screensaver, no power management, no update prompts - like the exam
# remote desktop.
set -euxo pipefail

for entry in xfce4-power-manager xscreensaver light-locker \
             xfce4-screensaver update-notifier; do
    f="/etc/xdg/autostart/${entry}.desktop"
    [[ -f "$f" ]] && echo 'Hidden=true' >> "$f"
done

# Firefox is the only browser, make every "open a link" path agree.
xdg-settings set default-web-browser firefox.desktop 2>/dev/null || true
