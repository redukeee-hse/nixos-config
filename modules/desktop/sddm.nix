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
