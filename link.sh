#!/bin/bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(uname -s)" != "Linux" ]; then
    echo "link.sh only links Linux configs (this host is $(uname -s)). Use symlink-mac.sh on macOS." >&2
    exit 1
fi

"$DOTFILES/install-apps.sh"

link_file() {
    local src="$1"
    local dest="$2"

    if [ -e "$dest" ] || [ -L "$dest" ]; then
        echo "backup: $dest -> $dest.bak"
        mv "$dest" "$dest.bak"
    fi

    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
    echo "linked: $dest -> $src"
}

# Linux (CachyOS / Arch). Omarchy, Hyprland, Fedora, macOS, and Windows configs are not linked.
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.config/oh-my-zsh/custom}"

link_file "$DOTFILES/zsh/.zshenv" "$HOME/.zshenv"
link_file "$DOTFILES/zsh/.zprofile" "$HOME/.zprofile"
link_file "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
link_file "$DOTFILES/zsh/linux.zsh" "$ZSH_CUSTOM/linux.zsh"
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    src="/usr/share/zsh/plugins/$plugin"
    if [ -d "$src" ]; then
        link_file "$src" "$ZSH_CUSTOM/plugins/$plugin"
    fi
done
link_file "$DOTFILES/git/config" "$HOME/.config/git/config"
link_file "$DOTFILES/tmux/.tmux.conf" "$HOME/.config/tmux/tmux.conf"
link_file "$DOTFILES/herdr/config.toml" "$HOME/.config/herdr/config.toml"
link_file "$DOTFILES/starship/.config/starship.toml" "$HOME/.config/starship.toml"
link_file "$DOTFILES/pi-agent/agents/verifier.md" "$HOME/.pi/agent/agents/verifier.md"
link_file "$DOTFILES/pi-agent/extensions/verifier" "$HOME/.pi/agent/extensions/verifier"
link_file "$DOTFILES/zed/settings.json" "$HOME/.config/zed/settings.json"
link_file "$DOTFILES/zed/keymap_linux.json" "$HOME/.config/zed/keymap.json"
if [ -d "$HOME/.config/zed/themes" ] && [ ! -L "$HOME/.config/zed/themes" ] && [ -z "$(ls -A "$HOME/.config/zed/themes")" ]; then
    rmdir "$HOME/.config/zed/themes"
fi
link_file "$DOTFILES/zed/themes" "$HOME/.config/zed/themes"

# opendeck profiles (copy to all device folders, symlinks not supported)
for device_dir in "$HOME/.config/opendeck/profiles/"*/; do
    [ -d "$device_dir" ] || continue
    for profile in "$DOTFILES/opendeck/profiles/"*.json; do
        [ -f "$profile" ] || continue
        dest="$device_dir$(basename "$profile")"
        cp "$profile" "$dest"
        echo "copied: $profile -> $dest"
    done
done

echo "done"
