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
  # We only use QEMU/KVM; drop cloud-hypervisor from virtchd so nixpkgs'
  # insecure cloud-hypervisor-53.1 (GHSA-v7p5-939x-236r) does not block builds.
  systemd.services.virtchd.path = lib.mkForce [ ];

  programs.virt-manager.enable = true;
  users.users.${settings.username}.extraGroups = [ "libvirtd" ];
}
