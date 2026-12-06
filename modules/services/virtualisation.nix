# Virtual machines, as in Ryoku (qemu + OVMF + virgl): libvirt with
# virt-manager; UEFI firmware and 3D acceleration come with QEMU in NixOS.
{ lib, settings, ... }:

{
  virtualisation.libvirtd = {
    enable = true;
    # Do not auto-start guests or hold up boot; libvirtd.socket starts the
    # daemon on demand when virt-manager or virsh connects.
    onBoot = "ignore";
  };
  systemd.services.libvirtd.wantedBy = lib.mkForce [ ];

  programs.virt-manager.enable = true;
  users.users.${settings.username}.extraGroups = [ "libvirtd" ];
}
