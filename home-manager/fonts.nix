{
  pkgs,
  lib,
  ...
}: {
  home.packages = with pkgs; [
    b612
    dm-mono
    ibm-plex
    inter
    michroma
    vegur
    nerd-fonts.iosevka
    nerd-fonts.blex-mono
    victor-mono
  ];
  fonts.fontconfig.enable = true;
}
