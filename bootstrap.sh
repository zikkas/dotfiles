#!/bin/sh
# First-time Linux setup: install chezmoi (and git), then apply dotfiles.
# Usage:
#   sh bootstrap.sh
#   CHEZMOI_REPO=https://github.com/yourname/dotfiles.git sh bootstrap.sh
set -eu

if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
else
    printf 'Error: run as root or install sudo.\n' >&2
    exit 1
fi

run_root() {
    if [ -n "$SUDO" ]; then
        "$SUDO" "$@"
    else
        "$@"
    fi
}

detect_pm() {
    for pm in dnf pacman zypper xbps-install apk apt-get; do
        if command -v "$pm" >/dev/null 2>&1; then
            printf '%s' "$pm"
            return 0
        fi
    done
    return 1
}

if ! PM="$(detect_pm)"; then
    printf 'Error: no supported package manager found.\n' >&2
    exit 1
fi

install_pkg() {
    case "$PM" in
    dnf)
        if ! run_root dnf install -y "$@"; then
            # RHEL clones need EPEL for chezmoi; harmless on Fedora if already enabled.
            printf 'Retrying with EPEL enabled...\n'
            run_root dnf install -y epel-release
            run_root dnf install -y "$@"
        fi
        ;;
    pacman)
        run_root pacman -Syu --needed --noconfirm "$@"
        ;;
    zypper)
        run_root zypper --non-interactive install "$@"
        ;;
    xbps-install)
        run_root xbps-install -Sy "$@"
        ;;
    apk)
        run_root apk add --update "$@"
        ;;
    apt-get)
        run_root apt-get update
        run_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@"
        ;;
    esac
}

if ! command -v chezmoi >/dev/null 2>&1; then
    if [ "$PM" = "apt-get" ] && ! apt-cache show chezmoi >/dev/null 2>&1; then
        printf 'Error: chezmoi is not in this Debian/Ubuntu release'\''s apt repos.\n' >&2
        printf 'Install via Snap, a .deb package, or the official binary instead.\n' >&2
        exit 1
    fi
    printf 'Installing chezmoi via %s...\n' "$PM"
    install_pkg chezmoi
fi

# chezmoi init needs git to clone the dotfiles repository.
if ! command -v git >/dev/null 2>&1; then
    printf 'Installing git via %s...\n' "$PM"
    install_pkg git
fi

REPO="${CHEZMOI_REPO:-https://github.com/zikkas/dotfiles.git}"

printf 'Initializing dotfiles from %s...\n' "$REPO"
chezmoi init --apply "$REPO"
