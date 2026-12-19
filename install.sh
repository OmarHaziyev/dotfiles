#!/usr/bin/env bash
# Restore this Hyprland setup on Arch/CachyOS. Safe to run more than once:
# anything it replaces is moved to ~/.dotfiles-backup/<timestamp>/ first.
set -euo pipefail

DOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
packages=1 wallpapers=1 session=1 sddm=0

usage() {
    cat <<'USAGE'
Usage: ./install.sh [options]
  --configs-only   only install config files, scripts and fonts
  --no-packages    skip installing packages
  --no-wallpapers  skip cloning the private wallpapers repo
  --sddm           also install and enable the SDDM login theme (uses sudo)
  -h, --help       show this help
USAGE
}

for arg in "$@"; do
    case "$arg" in
        --configs-only)  packages=0 wallpapers=0 session=0 ;;
        --no-packages)   packages=0 ;;
        --no-wallpapers) wallpapers=0 ;;
        --sddm)          sddm=1 ;;
        -h|--help)       usage; exit 0 ;;
        *)               usage >&2; exit 1 ;;
    esac
done

[ "$EUID" -ne 0 ] || { echo "Run this as your normal user, not root." >&2; exit 1; }

say()  { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }

backup() {
    local target="$1" rel="${1#"$HOME"/}"
    if [ -e "$target" ] || [ -L "$target" ]; then
        mkdir -p "$BACKUP/$(dirname "$rel")"
        mv -- "$target" "$BACKUP/$rel"
    fi
}

link() {
    [ "$(readlink -- "$2" 2>/dev/null || true)" = "$1" ] && return 0
    backup "$2"
    mkdir -p "$(dirname "$2")"
    ln -s -- "$1" "$2"
}

copy() {
    cmp -s -- "$1" "$2" && return 0
    backup "$2"
    mkdir -p "$(dirname "$2")"
    cp -- "$1" "$2"
}

if [ "$packages" = 1 ]; then
    say "Installing packages"
    mapfile -t wanted < <(grep -vE '^[[:space:]]*(#|$)' "$DOT/packages/rice.txt")
    sudo pacman -Syu --needed base-devel git
    repo=() aur=()
    for p in "${wanted[@]}"; do
        pacman -Qq "$p" >/dev/null 2>&1 && continue
        if pacman -Si "$p" >/dev/null 2>&1; then repo+=("$p"); else aur+=("$p"); fi
    done
    [ "${#repo[@]}" -eq 0 ] || sudo pacman -S --needed "${repo[@]}"
    if [ "${#aur[@]}" -gt 0 ]; then
        helper="$(command -v yay || command -v paru || true)"
        if [ -n "$helper" ]; then
            for p in "${aur[@]}"; do
                "$helper" -S --needed "$p" || warn "could not install $p"
            done
        else
            warn "no AUR helper (yay/paru) found; install these yourself: ${aur[*]}"
        fi
    fi
fi

say "Linking configs"
for d in "$DOT"/config/*;   do link "$d" "$HOME/.config/$(basename "$d")"; done
for f in "$DOT"/home/.[!.]*; do link "$f" "$HOME/$(basename "$f")"; done
for f in "$DOT"/bin/*;      do link "$f" "$HOME/.local/bin/$(basename "$f")"; done

say "Copying configs that apps rewrite themselves"
tmp="$(mktemp)"; trap 'rm -f "$tmp"' EXIT
while IFS= read -r -d '' f; do
    rel="${f#"$DOT"/copied/}"
    if [ "$rel" = spicetify/config-xpui.ini ]; then
        # spicetify records its own state here, so never overwrite an existing one
        [ -e "$HOME/.config/$rel" ] && continue
        sed "s#@HOME@#$HOME#g" "$f" > "$tmp"
        copy "$tmp" "$HOME/.config/$rel"
        chmod 644 "$HOME/.config/$rel"
    else
        copy "$f" "$HOME/.config/$rel"
    fi
done < <(find "$DOT/copied" -type f -print0)

say "Installing fonts"
for f in "$DOT"/fonts/*.ttf; do copy "$f" "$HOME/.local/share/fonts/$(basename "$f")"; done
if command -v fc-cache >/dev/null; then fc-cache "$HOME/.local/share/fonts" || warn "fc-cache failed"; fi

mkdir -p "$HOME/Pictures/Screenshots"

if [ "$wallpapers" = 1 ]; then
    say "Wallpapers"
    dir="$HOME/Pictures/Wallpapers"
    if [ -n "$(ls -A "$dir" 2>/dev/null)" ]; then
        echo "$dir already has files, leaving it alone."
    elif command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
        gh repo clone OmarHaziyev/wallpapers "$dir" || warn "could not clone the wallpapers repo"
    else
        warn "wallpapers are in a private repo: run 'gh auth login', then 'gh repo clone OmarHaziyev/wallpapers $dir'"
    fi
fi

if [ "$session" = 1 ]; then
    say "Applying theme settings and services"
    if command -v gsettings >/dev/null; then
        s=org.gnome.desktop.interface
        { gsettings set $s color-scheme prefer-dark &&
          gsettings set $s gtk-theme Breeze &&
          gsettings set $s icon-theme breeze-dark &&
          gsettings set $s font-name 'Inter 10' &&
          gsettings set $s cursor-theme breeze_cursors; } || warn "could not apply GTK settings"
    fi
    systemctl --user enable --now ydotool.service || warn "could not enable ydotool (Super+V pasting needs it)"
    sudo systemctl enable --now swayosd-libinput-backend.service || warn "could not enable the SwayOSD backend"
fi

if [ "$sddm" = 1 ]; then
    say "Installing the SDDM login theme"
    sudo pacman -S --needed sddm qt6-5compat qt6-declarative qt6-svg
    sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
    sudo cp -r "$DOT/system/sddm/material-you-dark" /usr/share/sddm/themes/
    printf '[Theme]\nCurrent=material-you-dark\n' | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
    sudo systemctl enable sddm.service || warn "could not enable SDDM; another login manager may be enabled"
fi

say "Done"
[ ! -d "$BACKUP" ] || echo "Replaced files were saved in $BACKUP"
echo "Log into Hyprland, then press Super+Shift+W to pick a wallpaper and generate the colours."
