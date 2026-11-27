#!/bin/bash
# Chainload Windows from its own ESP. Re-run after `omarchy refresh limine`,
# which replaces /boot/limine.conf. Kernel updates keep the entry; this hook
# puts it back if a refresh wiped it.
set -euo pipefail

PARTUUID=9196e057-f4ad-4fd9-824d-715cccd28f63
HOOK=/etc/boot/hooks/post.d/80-windows

if [[ ${EUID} -ne 0 ]]; then
  exec sudo "$0" "$@"
fi

if [[ $(readlink -f "$0") != $(readlink -f "$HOOK") ]]; then
  install -D -m 755 "$0" "$HOOK"
fi

mnt=$(mktemp -d)
cleanup() {
  umount "$mnt" 2>/dev/null || true
  rmdir "$mnt" 2>/dev/null || true
}
trap cleanup EXIT

mount "/dev/disk/by-partuuid/${PARTUUID}" "$mnt"
efi="$mnt/EFI/Microsoft/Boot/bootmgfw.efi"
[[ -f $efi ]] || {
  echo "bootmgfw.efi missing on ${PARTUUID}" >&2
  exit 1
}

# priority 1 sorts after Omarchy (50) and the EFI fallback (10), so default_entry: 2 is unchanged
limine-entry-tool --no-hooks --no-mutex --add-efi "Windows" "$efi" \
  --comment "Windows Boot Manager" --priority 1

# Omarchy's quiet 1s timeout boots before the menu is visible.
conf="${ESP_PATH:-/boot}/limine.conf"
sed -i -E 's/^[[:space:]]*quiet:.*/quiet: no/' "$conf"
sed -i -E 's/^[[:space:]]*timeout:.*/timeout: 5/' "$conf"
grep -Eq '^[[:space:]]*quiet:' "$conf" || sed -i '1a quiet: no' "$conf"
grep -Eq '^[[:space:]]*timeout:' "$conf" || sed -i '1i timeout: 5' "$conf"
