# Inter covers interface text, and JetBrains Mono Nerd Font covers code and
# icons. Noto Sans CJK and Noto Color Emoji provide fallback glyphs.
{ pkgs, ... }:

{
  # Otherwise the graphical session adds DejaVu, Liberation, FreeFont, Gyre,
  # Unifont and Noto CJK on top.
  fonts.enableDefaultPackages = false;

  fonts.packages = with pkgs; [
    adwaita-fonts # Adwaita Sans, the title font of the notification cards
    inter
    # Icon font for the Quickshell surfaces (Hub, OSD, notifications).
    material-symbols
    # Orbit typefaces for the lock screen (hyprlock).
    montserrat
    eb-garamond
    nerd-fonts.jetbrains-mono
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
  ];
}
