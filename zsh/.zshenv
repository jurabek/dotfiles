# env vars - sourced by ALL shells (including Zed, editors, etc.)

# secrets
if [ -f $HOME/.encrypt ]; then
    source $HOME/.encrypt
fi

# Oh My Zsh: distro package on CachyOS/Arch, user install elsewhere.
if [[ -f /usr/share/oh-my-zsh/oh-my-zsh.sh ]]; then
    export ZSH=/usr/share/oh-my-zsh
else
    export ZSH="$HOME/.oh-my-zsh"
fi
export ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.config/oh-my-zsh/custom}"

# PATH - add your binaries (hardcoded GOPATH to avoid circular dependency).
# Keep fish's user and system dirs even when this is not a login shell.
typeset -U path
path=(
  "$HOME/.local/bin"
  "$HOME/.pi/agent/bin"
  $path
  "$HOME/.local/go/bin"
  "$HOME/.cargo/bin"
  "$HOME/go/bin"
  "$HOME/.opencode/bin"
  /usr/local/bin
  /usr/bin
  /bin
  /usr/local/sbin
  /var/lib/flatpak/exports/bin
  /usr/bin/site_perl
  /usr/bin/vendor_perl
  /usr/bin/core_perl
)
local _p
typeset -A _seen
typeset -a _keep
for _p in $path; do
  [[ -d $_p ]] || continue
  [[ -n ${_seen[$_p]} ]] && continue
  _seen[$_p]=1
  _keep+=("$_p")
done
path=("$_keep[@]")
unset _p _seen _keep
export PATH

# Editor
export EDITOR=zeditor
export ELECTRON_OZONE_PLATFORM_HINT=wayland

# Node version manager
export NVM_DIR="$HOME/.nvm"

# GPU / Resolve
export HSA_OVERRIDE_GFX_VERSION=11.0.0
export OBS_WEBSOCKET_URL="obsws://localhost:4456/PZORf1nw0StQEbQQ"

# Docker/Podman
if command -v podman >/dev/null 2>&1; then
    export DOCKER_HOST="unix://$(podman info --format '{{.Host.RemoteSocket.Path}}')"
fi

# Bitwarden SSH Agent
export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
