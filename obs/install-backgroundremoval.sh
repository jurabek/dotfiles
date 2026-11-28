#!/bin/bash
# Clone upstream obs-backgroundremoval, build it, and install it for the current user.
set -euo pipefail

repo_url=https://github.com/royshil/obs-backgroundremoval
src_dir="${OBS_BGRM_SRC:-$HOME/src/obs-backgroundremoval}"
plugin_dir="${XDG_CONFIG_HOME:-$HOME/.config}/obs-studio/plugins/obs-backgroundremoval"

if [[ ! -f /etc/os-release ]] || ! grep -Eq '^ID(_LIKE)?=("?)?(cachyos|arch)' /etc/os-release; then
    printf 'ERROR: this script is for Arch or CachyOS.\n' >&2
    exit 1
fi

sudo pacman -S --needed --noconfirm \
    base-devel \
    cmake \
    ninja \
    git \
    curl \
    obs-studio \
    qt6-base \
    simde

mkdir -p "$(dirname "$src_dir")"
if [[ -d "$src_dir/.git" ]]; then
    git -C "$src_dir" remote set-url origin "$repo_url"
    git -C "$src_dir" fetch --tags origin
    git -C "$src_dir" checkout main
    git -C "$src_dir" pull --ff-only origin main
else
    git clone "$repo_url" "$src_dir"
fi

cmake -S "$src_dir" -B "$src_dir/build" -G Ninja \
    -DCMAKE_BUILD_TYPE=RelWithDebInfo \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_INSTALL_LIBDIR=lib

cmake --build "$src_dir/build" --parallel

rm -rf "$plugin_dir"
cmake --install "$src_dir/build" \
    --prefix "$plugin_dir" \
    --component UserPlugin

printf '\nInstalled:\n  %s\n' "$plugin_dir/bin/64bit/obs-backgroundremoval.so"
printf 'Source:\n  %s\n' "$src_dir"
printf 'Quit OBS completely, start it again, and add the Background Removal filter to a video source.\n'
