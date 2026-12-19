#!/usr/bin/env bash
# Generate the color palette from an image with pywal16, then push it to every
# consumer (rofi, waybar, swaync, terminals, SDDM, Hyprland borders).
# Light mode (theme-mode.sh) asks pywal for a light scheme, except for terminals.
# Usage: apply-palette.sh IMAGE [SATURATION]
set -uo pipefail

# Picture.png is reused for video frames; never serve a stale cached scheme.
rm -f "$HOME"/.cache/wal/schemes/*Picture_png* 2>/dev/null

# For grayscale / near-monochrome wallpapers (mean HSL saturation < 0.05),
# skip --saturate: forcing saturation on neutral grays (hue = 0 deg) turns them red.
sat_args=()
if [[ -n "${2:-}" ]]; then
   sat_args=(--saturate "$2")
else
   mean_sat=$(magick "$1" -scale 64x64! -colorspace HSL -channel G -separate -format '%[fx:mean]' info: 2>/dev/null || echo 1)
   if awk -v s="$mean_sat" 'BEGIN { exit !(s >= 0.05) }'; then
      sat_args=(--saturate 0.7)
   fi
fi

if [[ "$(cat "$HOME/.config/current/theme-mode" 2>/dev/null)" == light ]]; then
   # Terminals are translucent and stay dark: keep the dark scheme's terminal
   # files (kitty import, sequences replayed by the shell) over the light ones.
   wal -i "$1" -n -s -q "${sat_args[@]}" -b 010101
   keep=$(mktemp -d)
   cp "$HOME/.cache/wal/colors-kitty.conf" "$HOME/.cache/wal/sequences" "$keep/"
   wal -i "$1" -n -s -q "${sat_args[@]}" -l
   mv -f "$keep/colors-kitty.conf" "$keep/sequences" "$HOME/.cache/wal/"
   rmdir "$keep"
else
   wal -i "$1" -n -s -q "${sat_args[@]}" -b 010101
fi
"$HOME/.local/share/custom/bin/wal-color-export.sh"
