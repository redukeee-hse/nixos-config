{ lib, pkgs, options, settings, ... }:
let
  user = settings.username;

  # Same pointer as in Hyprland. The greeter can't see the user's home
  # profile, so the theme is passed to it explicitly. X11 doesn't scale the
  # screen, so the size matches Hyprland's 16 at its auto (~1.5x) scale.
  cursorTheme = "Bibata-Modern-Classic";
  cursorSize = 24;
  cursorPath = "${pkgs.bibata-cursors}/share/icons";

  # The current wallpaper, copied here by sync-sddm-theme.sh on every
  # wallpaper change (the greeter can't read the user's home).
  stateDir = "/var/lib/nixos-sddm";

  # SilentSDDM (flake input silent-sddm) with the wallpaper as one of its
  # backgrounds: a link resolved at login, so a new wallpaper needs no rebuild.
  # Volume and brightness keys before login. Hyprland's own bindings handle
  # them in the session, so this does nothing while Hyprland runs. Volume
  # goes to the greeter's PipeWire, or straight to ALSA if it has none.
  greeterKeys = pkgs.writeShellScript "greeter-keys" ''
    ${pkgs.procps}/bin/pgrep -x Hyprland >/dev/null && exit 0
    case "$1" in
      bright-up) exec ${pkgs.brightnessctl}/bin/brightnessctl -q set +5% ;;
      bright-down) exec ${pkgs.brightnessctl}/bin/brightnessctl -q set 5%- ;;
    esac
    rt=/run/user/$(${pkgs.coreutils}/bin/id -u sddm)
    if [ -S "$rt/pipewire-0" ]; then
      w() { ${pkgs.util-linux}/bin/runuser -u sddm -- env XDG_RUNTIME_DIR="$rt" ${pkgs.wireplumber}/bin/wpctl "$@"; }
      case "$1" in
        vol-up) w set-volume --limit 1.0 @DEFAULT_AUDIO_SINK@ 5%+; w set-mute @DEFAULT_AUDIO_SINK@ 0 ;;
        vol-down) w set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
        mute) w set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
      esac
    else
      a() { ${pkgs.alsa-utils}/bin/amixer -q set Master "$@"; }
      case "$1" in
        vol-up) a 5%+ unmute ;;
        vol-down) a 5%- ;;
        mute) a toggle ;;
      esac
    fi
  '';

  silent = options.programs.silentSDDM.package.default.overrideAttrs (old: {
    installPhase = old.installPhase + ''
      ln -s ${stateDir}/background.jpg $out/share/sddm/themes/silent/backgrounds/wallpaper.jpg
    '';
  });
in {
  # Login screen: SilentSDDM, the white "glass" preset over the wallpaper.
  # A clock first; any key or click brings up the avatar and password.
  programs.silentSDDM = {
    enable = true;
    package = silent;
    theme = "default";
    settings = {
      # The greeter runs on X11 without scaling; 1.5 suits ~1.5x
      # laptop panels; set 1.0 on a regular monitor.
      "General" = {
        scale = 1.5;
      };
      "LockScreen.Clock" = {
        font-size = 96;
      };
      "LockScreen.Date" = {
        font-size = 16;
      };
      "LockScreen" = {
        background = "wallpaper.jpg";
        blur = 48;
        brightness = -0.1;
      };
      "LoginScreen" = {
        background = "wallpaper.jpg";
        blur = 24;
        brightness = -0.15;
      };
    };
  };

  # Keycodes: 224/225 brightness down/up, 113 mute, 114/115 volume down/up.
  services.actkbd = {
    enable = true;
    bindings = [
      { keys = [ 225 ]; events = [ "key" "rep" ]; command = "${greeterKeys} bright-up"; }
      { keys = [ 224 ]; events = [ "key" "rep" ]; command = "${greeterKeys} bright-down"; }
      { keys = [ 115 ]; events = [ "key" "rep" ]; command = "${greeterKeys} vol-up"; }
      { keys = [ 114 ]; events = [ "key" "rep" ]; command = "${greeterKeys} vol-down"; }
      { keys = [ 113 ]; events = [ "key" ]; command = "${greeterKeys} mute"; }
    ];
  };

  systemd.tmpfiles.rules = [
    "d ${stateDir} 0755 ${user} users -"
  ];

  # A background for the very first login, before sync-sddm-theme.sh has run.
  system.activationScripts.initializeNixOSSddmTheme = {
    deps = [ "users" ];
    text = ''
      install -d -m 0755 -o ${user} -g users ${stateDir}
      if [[ ! -e ${stateDir}/background.jpg ]]; then
        install -m 0644 -o ${user} -g users \
          ${./assets/login-background.jpg} \
          ${stateDir}/background.jpg
      fi
    '';
  };

  # Standalone graphical login straight into Hyprland.
  services.displayManager.defaultSession = "hyprland";
  # The login screen runs on X11: under weston (kiosk shell) the pointer can
  # be invisible on some laptops. Hyprland itself still starts on Wayland.
  services.xserver.enable = true;
  services.xserver.excludePackages = [ pkgs.xterm ];

  # Full RGB range (0-255) on every external output. On "Automatic" i915
  # sends limited range (16-235) for TV-style modes such as 4K@120, and the
  # monitor shows black as dark grey. Hyprland can't set this connector
  # property, but the kernel keeps it until reboot, through replugging and
  # into the session, so the greeter's X server sets it once per login screen.
  services.xserver.displayManager.setupCommands = ''
    for out in $(${pkgs.xrandr}/bin/xrandr --prop | ${pkgs.gawk}/bin/awk '
      /^[^ \t]/ { o = $1 } /Broadcast RGB:/ && o !~ /^eDP/ { print o }'); do
      ${pkgs.xrandr}/bin/xrandr --output "$out" --set "Broadcast RGB" "Full" || true
    done
  '';
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false;
    settings.Users.HideUsers = "root";
    # The silentSDDM module sets this too (its QML imports and the virtual
    # keyboard); both lists are merged here.
    settings.General.GreeterEnvironment = lib.mkForce (builtins.concatStringsSep "," [
      "QML2_IMPORT_PATH=${silent}/share/sddm/themes/silent/components/"
      "QT_IM_MODULE=qtvirtualkeyboard"
      # A stable /run/current-system URL can reuse stale QML compiled before
      # a rebuild: Nix store files also share a normalized modification time.
      "QML_DISABLE_DISK_CACHE=1"
      "XCURSOR_PATH=${cursorPath}"
      "XCURSOR_THEME=${cursorTheme}"
      "XCURSOR_SIZE=${toString cursorSize}"
    ]);
  };
}
