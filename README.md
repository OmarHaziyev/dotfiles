# Hyprland dotfiles

My Hyprland setup for CachyOS / Arch. Picking a wallpaper recolours the whole desktop through [matugen](https://github.com/InioX/matugen).

**Last used with:** Hyprland 0.57.1 and its Lua config. Older versions that only read `hyprland.conf` won't work.

## Restore

```sh
sudo pacman -S --needed git github-cli
gh auth login                      # needed for the private wallpapers repo
git clone https://github.com/OmarHaziyev/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh                       # add --sddm for the login screen theme
```

Then log into Hyprland and press `Super+Shift+W` to choose a wallpaper.

- Files that get replaced are moved to `~/.dotfiles-backup/`.
- `./install.sh --configs-only` skips packages, services and wallpapers.
- AUR packages need `yay` or `paru`.
- Keep the repo where you cloned it, because the configs are symlinks into it.

Set up by hand if you want them:

- **Spotify theme:** open Spotify once, then run `spicetify backup apply`.
- **Discord colours:** install Vencord, then enable QuickCSS in its settings.

## Layout

| Path | Goes to |
|---|---|
| `config/` | Symlinked into `~/.config/` |
| `copied/` | Copied into `~/.config/`, since these apps rewrite their own files |
| `home/` | Symlinked into `~/` |
| `bin/` | Symlinked into `~/.local/bin/` |
| `fonts/` | `~/.local/share/fonts/` |
| `system/sddm/` | Login theme, only with `--sddm` |
| `packages/rice.txt` | What `install.sh` installs |
| `packages/all-*.txt` | Everything the old system had, for reference |
| `extras/` | Old bits that were no longer in use |

## Keybinds

| Keys | Action |
|---|---|
| `Super+Q` | Terminal (kitty) |
| `Super+S` | App launcher |
| `Super+E` / `Super+B` | Files / browser |
| `Super+W` | Close window |
| `Super+F` / `Super+J` / `Super+O` | Float / toggle split / pseudo-tile |
| `Super+1`–`0` | Switch workspace (add `Shift` to move the window) |
| `Super+arrows` | Move focus |
| `Super+V` / `Super+.` | Clipboard history / emoji picker |
| `Super+Shift+W` | Wallpaper and colours |
| `Super+N` | Notifications |
| `Super+P` | Display mode |
| `Super+Alt+W` / `Super+Alt+B` | Wi-Fi / Bluetooth |
| `Super+L` / `Super+Shift+P` | Lock / power menu |
| `Super+I` | Hyprland settings (HyprMod) |
| `Super+R` | Restart waybar |
| `Print` / `Super+Print` | Screenshot and edit / copy to clipboard |

All of them are in `config/hypr/modules/binds.lua`.

## Changing things

Edit files in `~/.config` as usual, then commit from `~/dotfiles`. Changing wallpaper rewrites the generated `colors.*` files, so they'll show up in `git status`. Files under `copied/` have to be copied back by hand.

## Machine-specific bits

- Scaling is 1.25, in `config/hypr/modules/monitors.lua` and `env.lua`.
- The swaync brightness slider uses `intel_backlight`, in `config/swaync/config.json`.

## Credits

The login theme is `material-you-dark` by Darkkal44 & Kaonaci, from [qylock](https://github.com/Darkkal44/qylock). The Neovim config is based on the [LazyVim](https://github.com/LazyVim/LazyVim) starter.
