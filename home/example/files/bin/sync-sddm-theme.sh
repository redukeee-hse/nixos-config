#!/usr/bin/env bash
# Copies the current wallpaper to /var/lib/nixos-sddm, where the login
# screen (SilentSDDM, modules/desktop/sddm.nix) reads it as its background.
set -euo pipefail

state_dir="/var/lib/nixos-sddm"
wallpaper="${1:-$HOME/.config/current/Wallpapers/Picture.png}"

[[ -d "$state_dir" && -w "$state_dir" ]] || exit 0
[[ -r "$wallpaper" ]] || exit 0

background_tmp=$(mktemp "$state_dir/.background.XXXXXX")
trap 'rm -f "$background_tmp"' EXIT

cp -- "$wallpaper" "$background_tmp"
chmod 0644 "$background_tmp"
mv -f "$background_tmp" "$state_dir/background.jpg"
trap - EXIT
