#!/bin/bash
set -euo pipefail

src="${HOME}/selfhosted/raspberrypi/caddy/Caddyfile"
dest="${HOME}/caddy/Caddyfile"

if [ ! -f "$src" ]; then
    echo "missing source Caddyfile: $src" >&2
    exit 1
fi

mkdir -p "${HOME}/caddy"

if [ -L "$dest" ]; then
    sudo ln -sfn "$src" "$dest"
elif [ -e "$dest" ]; then
    echo "backup: $dest -> ${dest}.bak"
    sudo mv "$dest" "${dest}.bak"
    sudo ln -sfn "$src" "$dest"
else
    sudo ln -sfn "$src" "$dest"
fi

echo "linked: $dest -> $src"
echo "Portainer stack: ${HOME}/selfhosted/raspberrypi/caddy/docker-compose.yml"
echo "Cloudflare token: ${HOME}/selfhosted/raspberrypi/caddy/.env"
