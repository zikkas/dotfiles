#!/bin/sh
set -eu

install_chezmoi() {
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

    if command -v dnf >/dev/null 2>&1; then
        # Note: RHEL/clones need EPEL enabled first
        run_root dnf install -y chezmoi
    elif command -v pacman >/dev/null 2>&1; then
        run_root pacman -Syu --needed --noconfirm chezmoi
    elif command -v zypper >/dev/null 2>&1; then
        run_root zypper --non-interactive install chezmoi
    elif command -v xbps-install >/dev/null 2>&1; then
        run_root xbps-install -Sy chezmoi
    elif command -v apk >/dev/null 2>&1; then
        run_root apk add chezmoi
    elif command -v apt-get >/dev/null 2>&1; then
        run_root apt-get update
        if apt-cache show chezmoi >/dev/null 2>&1; then
            run_root apt-get install -y chezmoi
        else
            printf 'Error: chezmoi is not in this Debian/Ubuntu release'\''s apt repos.\n' >&2
            printf 'Install via Snap, a .deb package, or the official binary instead.\n' >&2
            exit 1
        fi
    else
        printf 'Error: no supported package manager found.\n' >&2
        exit 1
    fi
}

if ! command -v chezmoi >/dev/null 2>&1; then
    install_chezmoi
fi

REPO="https://github.com/zikkas/dotfiles.git"

printf 'Initializing dotfiles from %s...\n' "$REPO"
chezmoi init --apply "$REPO"
