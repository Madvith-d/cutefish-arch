#!/usr/bin/env bash
# One-line installer for the Cutefish desktop on Arch Linux:
#   curl -fsSL https://raw.githubusercontent.com/Madvith-d/cutefish-arch/main/install.sh | sudo bash
#
# Adds the CI-built pacman repository to /etc/pacman.conf and installs the
# cutefish-desktop meta package. Later updates arrive with a plain
#   sudo pacman -Syu
set -euo pipefail

REPO_URL="https://github.com/Madvith-d/cutefish-arch/releases/download/repo"

if [ "$(id -u)" -ne 0 ]; then
    if command -v sudo >/dev/null 2>&1; then
        exec sudo bash "$0" "$@"
    fi
    echo "This installer must run as root. Try: curl -fsSL ... | sudo bash" >&2
    exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
    echo "pacman not found. This installer is for Arch Linux (and derivatives like CachyOS, EndeavourOS, Manjaro)." >&2
    exit 1
fi
if [ "$(uname -m)" != "x86_64" ]; then
    echo "The repository currently ships x86_64 packages only; this machine is $(uname -m)." >&2
    exit 1
fi

echo "==> Adding the cutefish pacman repository to /etc/pacman.conf"
if grep -qE '^\[cutefish\]' /etc/pacman.conf; then
    echo "    already present"
else
    printf '\n[cutefish]\nSigLevel = Never\nServer = %s\n' "$REPO_URL" >> /etc/pacman.conf
fi

echo "==> Installing cutefish-desktop"
pacman -Sy --needed --noconfirm cutefish-desktop

echo ""
echo "Done. Log out, pick 'Cutefish (Wayland)' at your display manager (GDM, SDDM or LightDM),"
echo "and log in. Future updates come with: sudo pacman -Syu"
echo ""
echo "Note: the packages install files such as /usr/bin/cutefish-compositor. If you"
echo "previously built and installed Cutefish by hand, that install is replaced."
