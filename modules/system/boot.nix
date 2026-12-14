{ pkgs, ... }:
let
  # A thin white ring spinning on black (adi1090x "spinner_alt").
  splashTheme = pkgs.adi1090x-plymouth-themes.override {
    selected_themes = [ "spinner_alt" ];
  };
in
{
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub = {
    enable = true;
    devices = [ "nodev" ];
    efiSupport = true;
    # Finds other systems (e.g. Windows) for the boot menu. If NixOS is the
    # only system, set this to false and add `timeoutStyle = "hidden";` to
    # skip the menu (hold Esc to show it).
    useOSProber = true;
    # No gray NixOS wallpaper while GRUB loads the kernel: plain black, so
    # the screen goes straight from the firmware logo to the boot splash.
    splashImage = null;
    backgroundColor = "#000000";
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Boot splash: a minimal spinner on black instead of status lines.
  # Tip: add your GPU driver to boot.initrd.kernelModules in
  # local/configuration.nix ("i915" for Intel, "amdgpu" for AMD) so the splash
  # appears at native resolution right away.
  boot.plymouth = {
    enable = true;
    theme = "spinner_alt";
    themePackages = [ splashTheme ];
    # Fixed 2x scale: the frames are drawn for ~1x screens and would be tiny
    # on high-DPI panels.
    extraConfig = "DeviceScale=2";
  };

  # Quiet boot: no kernel/systemd status lines under the splash.
  # Errors still get through: kernel messages at KERN_CRIT and above, and with
  # `quiet` systemd only prints a unit status when it fails or hangs.
  boot.consoleLogLevel = 3;
  boot.initrd.verbose = false;
  boot.kernelParams = [
    "quiet"
    "udev.log_level=3"
    "rd.udev.log_level=3"
    "vt.global_cursor_default=0"
  ];

  # Clean /tmp on every boot (stays on NVMe so large builds don't exhaust RAM).
  boot.tmp.cleanOnBoot = true;

  # Compressed swap in RAM: under memory pressure pages go to zram first,
  # which is much faster than a disk swap partition.
  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  # Tune VM reclaim for zram instead of rotational disk defaults: read single
  # pages on swap-in (page-cluster=0) and avoid aggressive watermark boosting.
  boot.kernel.sysctl = {
    "vm.page-cluster" = 0;
    "vm.watermark_boost_factor" = 0;
    "vm.watermark_scale_factor" = 125;
  };
}
