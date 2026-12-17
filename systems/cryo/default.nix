{pkgs, ...}: let
  auraSSHKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJmjGIsSO9jE85xNPzzp0AWfOSXVL4qQ3cuXeKCvxe+q";
in {
  imports = [
    ./hardware-config.nix
    ./cyac.nix
  ];

  universe.base.enable = true;
  # universe.base defaults to an EOL kernel; this pins 6.18 + zfs_2_4
  universe.kernel.enable = true;

  boot.tmp.cleanOnBoot = true;
  zramSwap.enable = true;

  # universe.base turns NetworkManager on by default.
  networking.networkmanager.enable = false;

  networking.hostName = "cryo";
  networking.domain = "internal";
  # required by zfs, must be unique per host
  networking.hostId = "a848b8da";

  networking.useDHCP = false;
  networking.useNetworkd = true;

  # "both" turns on v4 + v6 forwarding and keeps the loose rpfilter
  # that "client" (the universe.base default) sets.
  services.tailscale.useRoutingFeatures = "both";

  systemd.network = {
    enable = true;
    # What tailscale asks for on forwarding nodes. A .link file replaces
    # 99-default.link for matched devices, so the naming policies are
    # repeated here to keep the enpXsY name.
    links."10-wan-gro" = {
      matchConfig.Driver = "virtio_net";
      linkConfig = {
        NamePolicy = "keep kernel database onboard slot path";
        AlternativeNamesPolicy = "database onboard slot path";
        MACAddressPolicy = "persistent";
        GenericReceiveOffloadUDPForwarding = true;
        GenericReceiveOffloadList = false;
      };
    };
    networks."10-wan" = {
      matchConfig.Name = "en*";
      networkConfig = {
        DHCP = "yes";
        IPv6AcceptRA = true;
      };
    };
  };

  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = false;

  users.users.root.openssh.authorizedKeys.keys = [
    "${auraSSHKey}"
  ];

  users.users.aurelia = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    openssh.authorizedKeys.keys = [
      "${auraSSHKey}"
    ];
    shell = pkgs.fish;
  };
  nix.settings.trusted-users = ["aurelia"];

  programs.fish.enable = true;

  boot.loader.systemd-boot.configurationLimit = 5;
  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "-d";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
