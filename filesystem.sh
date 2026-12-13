#!/bin/bash
set -euo pipefail
base=$1
output=$2
size=$3
if (( EUID != 0 )); then
    exec fakeroot bash "$0" "$@"
fi

sha256=c1e67ef7b17a6300e136118bd1dc04725009cb376c1aad10abcf8cd453628d58
printf '%s  %s\n' "$sha256" "$base" | sha256sum -c -
mkdir -p "$(dirname "$output")"
work=$(mktemp -d "$(dirname "$output")/sfos.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
root=$work/root
mkdir "$root"
tar --numeric-owner --same-owner --same-permissions --delay-directory-restore -xzf "$base" -C "$root"
cp -R overlay/. "$root/"
chmod 755 "$root/sbin/sfos-init"
truncate -s "$size" "$work/root.ext4"
mke2fs -q -F -t ext4 -L sfos-root -m 0 -b 4096 -O ^metadata_csum_seed,^orphan_file -d "$root" "$work/root.ext4"
e2fsck -fn "$work/root.ext4"
mv "$work/root.ext4" "$output"
