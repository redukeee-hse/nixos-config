> [!IMPORTANT]
> **Archived — migrated to Arch Linux.** This NixOS configuration is no longer maintained. The active desktop setup (same Hyprland + Quickshell + Waybar + dynamic `pywal16` theme, now configured in Lua on Arch Linux) lives in **[redukeee-hse/arch-config](https://github.com/redukeee-hse/arch-config)**.

<div align="center">
  <img src="https://raw.githubusercontent.com/redukeee-hse/redukeee-hse/main/orbit.gif" width="230" alt="An astronaut holding a ringed planet" />
  <h3>My NixOS + Hyprland desktop</h3>
  <p>I write Go on this laptop. When I change the wallpaper, the bar, terminal and window borders pick up its colours.</p>
  <a href="#install"><img src="https://img.shields.io/badge/NixOS-26.05-EFB9F0?style=flat-square&logo=nixos&logoColor=EFB9F0&labelColor=21143C" height="28" alt="NixOS 26.05" /></a>
  <a href="https://t.me/redukeee"><img src="https://img.shields.io/badge/Telegram-@redukeee-EFB9F0?style=flat-square&logo=telegram&logoColor=EFB9F0&labelColor=21143C" height="28" alt="Telegram @redukeee" /></a>
</div>

<p align="center">
  <img height="40" src="https://skillicons.dev/icons?i=nix" alt="Nix" /> &nbsp;&nbsp;
  <img height="40" src="https://skillicons.dev/icons?i=linux" alt="Linux" /> &nbsp;&nbsp;
  <img height="40" src="https://skillicons.dev/icons?i=bash" alt="Bash" /> &nbsp;&nbsp;
  <img height="40" src="https://skillicons.dev/icons?i=go" alt="Go" /> &nbsp;&nbsp;
  <img height="40" src="https://skillicons.dev/icons?i=docker" alt="Docker" />
</p>

<p align="center">
  <a href="#install">Install</a> · <a href="docs/guide.md#установка">Русский</a> · <a href="docs/guide.md#install">English</a> · <a href="docs/guide.md#day-to-day">Shortcuts</a>
</p>

<a href="docs/screenshots/desktop.jpg"><img src="docs/screenshots/desktop.jpg" width="100%" alt="An astronaut drifting beside a violet ringed planet under a slim Waybar" /></a>

<table>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/screenshots/wallpapers.jpg"><img src="docs/screenshots/wallpapers.jpg" width="100%" alt="Wallpaper previews fanned out over the desktop" /></a>
      <h4>Wallpapers · <code>Super + W</code></h4>
      Each theme remembers its own wallpaper. Switch between light and dark with <code>Super + Shift + Space</code>.
    </td>
    <td width="50%" valign="top">
      <a href="docs/screenshots/hub.jpg"><img src="docs/screenshots/hub.jpg" width="100%" alt="The Appearance page in the Quickshell settings hub" /></a>
      <h4>Hub · <code>Super + I</code></h4>
      I keep the dock hidden. Turn it on in Appearance or open Keys for the shortcut list.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="docs/screenshots/terminal.jpg"><img src="docs/screenshots/terminal.jpg" width="100%" alt="Floating kitty window with a compact NixOS system summary" /></a>
      <h4>Terminal · <code>Super + Q</code></h4>
      A floating kitty window with fish and fastfetch. For a tiled terminal, press <code>Super + Enter</code>.
    </td>
    <td width="50%" valign="top">
      <a href="docs/screenshots/power.jpg"><img src="docs/screenshots/power.jpg" width="100%" alt="Power controls along the right edge of a blurred violet wallpaper" /></a>
      <h4>Power · <code>Super + Esc</code></h4>
      Lock the screen, sign out or shut down. The lock screen uses the current wallpaper too.
    </td>
  </tr>
</table>

<p align="center"><sub><a href="docs/wallpapers/orbit.png">Orbit wallpaper · 3840 × 2560 PNG</a> · Screenshots captured at 2520 × 1680.</sub></p>

## Install

Start on an existing x86_64 NixOS system with UEFI and a regular account with sudo. Use an empty destination at `~/nixos-config`. The update scripts expect that path.

```bash
nix-shell -p git --run 'git clone https://github.com/redukeee-hse/nixos-config.git ~/nixos-config'
cd ~/nixos-config
./scripts/configure-local.sh --no-vpn-apps
```

Check `local/settings.nix` and `local/hardware-configuration.nix` before switching. Keep your original `stateVersion`. Put machine-specific changes in [local/configuration.nix](local.example/configuration.nix) and extra apps in [local/home.nix](local.example/home.nix).

```bash
./scripts/rebuild.sh build
./scripts/rebuild.sh
```

Reboot and choose Hyprland in SDDM. Run `rebuild` after local changes or `update` to pull and apply a new version.

> [!IMPORTANT]
> If you use nginx or PostgreSQL, [enable them locally before updating](docs/guide.md#which-apps-get-installed). The new defaults leave both off and close ports 80 and 443.

## What I use

| | |
| --- | --- |
| Desktop | [Hyprland](home/example/files/config/hypr) · [Quickshell](home/example/files/config/quickshell) · [Waybar](home/example/files/config/waybar) · [pywal](home/example/files/bin/apply-palette.sh) |
| Apps | Zen · Telegram · VS Code · Nautilus · Zathura · OnlyOffice · LibreOffice |
| Development | Go · Python · .NET · Docker · [Redis and Kafka](modules/services/dev-services.nix) · [Local observability tools](modules/services/observability.nix) |
| Optional | `vpnApps = true;` adds Spotify, Discord, Notion and Notion Calendar. ChatGPT Desktop also needs `chatgpt = true;` in `local/settings.nix`. |

[Full guide](docs/guide.md#install) · [Установка и настройка](docs/guide.md#установка) · [Local settings](local.example/settings.nix) · [My GitHub](https://github.com/redukeee-hse)

## Credits

[Aditya Shakya](https://github.com/adi1090x/plymouth-themes) made the Plymouth spinner and [uiriansan](https://github.com/uiriansan/SilentSDDM) made the login theme. The settings panel and power menu adapt [43PR’s dotfiles](https://github.com/43PR/dotfiles) (MIT). [rosa](https://github.com/fedyaqq34356/rosa) inspired the notifications and [Ryoku](https://github.com/Ryoku-dev/ryoku) inspired the wallpaper transitions.
