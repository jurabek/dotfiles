#!/bin/bash
# Install apps whose configs are linked by link.sh. Skips anything already on PATH.
set -euo pipefail

has() {
    command -v "$1" >/dev/null 2>&1
}

mkdir -p "$HOME/.local/bin"

if has pi; then
    echo "already installed: pi ($(command -v pi))"
else
    echo "installing pi..."
    curl -fsSL https://pi.dev/install.sh | sh
fi

if has starship; then
    echo "already installed: starship ($(command -v starship))"
else
    echo "installing starship..."
    # -y skips the prompt; ~/.local/bin avoids a sudo install into /usr/local/bin.
    curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"
fi

if has zed || has zeditor; then
    echo "already installed: zed ($(command -v zed 2>/dev/null || command -v zeditor))"
else
    echo "installing zed..."
    curl -f https://zed.dev/install.sh | sh
fi

if has herdr; then
    echo "already installed: herdr ($(command -v herdr))"
else
    echo "installing herdr..."
    curl -fsSL https://herdr.dev/install.sh | sh
fi

if has opendeck; then
    echo "already installed: opendeck ($(command -v opendeck))"
else
    echo "installing opendeck..."
    # Prompts for sudo, optional Wine/Node, and whether to launch. On Arch it installs the opendeck package.
    curl -fsSL https://raw.githubusercontent.com/nekename/OpenDeck/main/install_opendeck.sh | bash
fi
