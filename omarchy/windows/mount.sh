#!/bin/bash
# Mount the Windows NTFS volume at /mnt/windows on first access, not at boot.
# Re-run after a reinstall. ntfs3 refuses a dirty volume (Windows Fast Startup);
# do not re-enable it. shortcut: no nofail, add it if a dirty volume should fail
# fast instead of hanging an ls of /mnt/windows.
# uid/gid: ntfs3 otherwise owns every file as root, and Steam treats the
# drive as 0 bytes free when it cannot create .steam_exec_test. SUDO_UID is
# set by the sudo re-exec; a direct root shell has neither and stays root-owned.
set -euo pipefail

UUID=905EE5175EE4F6BE
MNT=/mnt/windows
OWNER_UID=${SUDO_UID:-$(id -u)}
OWNER_GID=${SUDO_GID:-$(id -g)}
LINE="UUID=${UUID}  ${MNT}  ntfs3  defaults,noauto,x-systemd.automount,uid=${OWNER_UID},gid=${OWNER_GID}  0  0"

ensure_line() {
  local fstab=$1
  if grep -qxF "$LINE" "$fstab"; then
    return 0
  fi
  if grep -q "^UUID=${UUID}[[:space:]]" "$fstab"; then
    echo "refusing to replace existing windows fstab line in $fstab" >&2
    return 1
  fi
  printf '\n# windows\n%s\n' "$LINE" >> "$fstab"
}

self_check() {
  local tmp
  tmp=$(mktemp)
  ensure_line "$tmp"
  ensure_line "$tmp"
  [[ $(grep -cF "$LINE" "$tmp") -eq 1 ]]
  printf 'UUID=%s  /elsewhere  ntfs3  defaults  0  0\n' "$UUID" > "$tmp"
  ensure_line "$tmp" && return 1
  grep -q /elsewhere "$tmp"
  rm -f "$tmp"
  echo "ok"
}

if [[ ${1:-} == --self-check ]]; then
  self_check
  exit 0
fi

if [[ ${EUID} -ne 0 ]]; then
  exec sudo "$0" "$@"
fi

[[ -e /dev/disk/by-uuid/$UUID ]] || {
  echo "windows volume $UUID is not present" >&2
  exit 1
}

mkdir -p "$MNT"
if grep -qxF "$LINE" /etc/fstab; then
  exit 0
fi
ensure_line /etc/fstab
systemctl daemon-reload
systemctl restart mnt-windows.automount
