#!/usr/bin/env bash
# Switch between power profiles (power-profiles-daemon) and disable Hyprland
# blur while power-saver is active to save iGPU power.
#   power-profile.sh toggle         flip between balanced and power-saver
#   power-profile.sh set <profile>  set an explicit profile (power-saver/balanced/performance)
#   power-profile.sh status         JSON for the Waybar module: empty unless power-saver is on
set -uo pipefail

apply_profile() {
   local target="$1"
   powerprofilesctl set "$target"
   if [[ "$target" == power-saver ]]; then
      hyprctl keyword decoration:blur:enabled false >/dev/null 2>&1 || true
   else
      hyprctl keyword decoration:blur:enabled true >/dev/null 2>&1 || true
   fi
   pkill -RTMIN+8 -f '^waybar( |$)' 2>/dev/null || true
}

case "${1:-status}" in
toggle)
   if [[ "$(powerprofilesctl get)" == power-saver ]]; then
      apply_profile balanced
   else
      apply_profile power-saver
   fi
   ;;
set)
   apply_profile "${2:-balanced}"
   ;;
status)
   if [[ "$(powerprofilesctl get 2>/dev/null)" == power-saver ]]; then
      echo '{"text": "󰌪", "class": "power-saver", "tooltip": "Включён режим энергосбережения\nНажмите, чтобы вернуть обычный режим"}'
   else
      echo '{"text": ""}'
   fi
   ;;
esac
