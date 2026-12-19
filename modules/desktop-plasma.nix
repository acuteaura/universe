{
  pkgs,
  lib,
  config,
  ...
}: {
  options.universe.desktop-plasma.enable = with lib; mkEnableOption "Enable KDE Plasma desktop environment";

  config = lib.mkIf config.universe.desktop-plasma.enable {
    # Enable desktop-base by default when plasma is enabled
    universe.desktop-base.enable = lib.mkDefault true;

    services.desktopManager.plasma6.enable = true;
    services.displayManager = {
      defaultSession = lib.mkDefault "plasma";
      sddm = {
        enable = lib.mkDefault true;
        wayland.enable = lib.mkDefault true;
      };
    };

    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      elisa
      kdepim-runtime
      konsole
      oxygen
      plasma-browser-integration
    ];

    environment.systemPackages = with pkgs;
      [
        qt6.qtimageformats

        kdePackages.filelight
        kdePackages.kdeconnect-kde
        kdePackages.kio
        kdePackages.krfb
        kdePackages.partitionmanager
        kdePackages.plasma-thunderbolt
        kdePackages.plasma-vault
        kdePackages.powerdevil
        kdePackages.krecorder
        kdePackages.kio-fuse

        kdePackages.qtstyleplugin-kvantum

        # required for system info
        clinfo
        mesa-demos
        vulkan-tools
      ];

    programs.kdeconnect.enable = true;
    networking.firewall = rec {
      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        }
      ];
      allowedUDPPortRanges = allowedTCPPortRanges;
    };
  };
}
