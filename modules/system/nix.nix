{
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Keep the Nix store from growing forever: hard-link identical files and
  # drop generations older than two weeks once a week.
  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  # Support dynamically linked binaries installed by development tools.
  programs.nix-ld.enable = true;
}
