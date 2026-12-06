{pkgs, ...}: let
  auraSSHKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJmjGIsSO9jE85xNPzzp0AWfOSXVL4qQ3cuXeKCvxe+q";
in {
  imports = [
    ./nginx.nix
    ./hardware-config.nix
    ./postgres.nix

    ./gts.nix
    ./gts-backup.nix

    ./mastodon.nix

    ./keycloak.nix

    ./owncast.nix

    ./overlays.nix
  ];

  networking.extraHosts = let
    publicIP = "89.167.0.203";
  in ''
    ${publicIP} gts.foxsnuggl.es
    ${publicIP} problematic.solutions
    ${publicIP} social.problematic.solutions
    ${publicIP} owncast.nullvoid.space
  '';

  universe.base.enable = true;
  universe.kernel.enable = true;
  virtualisation = {
    containers.enable = true;
    podman.enable = true;
  };
  virtualisation.quadlet.autoEscape = true;

  boot.tmp.cleanOnBoot = true;
  zramSwap.enable = true;

  # universe.base turns NetworkManager on by default.
  networking.networkmanager.enable = false;

  networking.useDHCP = false;
  networking.useNetworkd = true;
  networking.hostId = "627b3692";

  networking.hostName = "sirpinski";
  networking.domain = "nullvoid.space";

  systemd.network = {
    enable = true;
    networks."10-wan" = {
      matchConfig.Name = "enp*";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = false;
      };
      address = [
        "2a01:4f8:c012:262a::1/64"
      ];
      routes = [
        {
          Gateway = "fe80::1";
          GatewayOnLink = true;
        }
      ];
    };
  };

  services.openssh.settings.PasswordAuthentication = false;

  users.users.root.openssh.authorizedKeys.keys = [
    ''${auraSSHKey}''
  ];

  users.users.aurelia = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    openssh.authorizedKeys.keys = [
      "${auraSSHKey}"
    ];
    shell = pkgs.fish;
  };

  programs.fish.enable = true;

  # nixos sucks tbh
  networking.firewall.interfaces."podman*".allowedUDPPorts = [
    53
    5353
  ];

  # systemd-networkd must not manage podman bridges or it will down them
  systemd.network.networks."99-podman" = {
    matchConfig.Name = "podman*";
    linkConfig.Unmanaged = true;
  };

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
  system.stateVersion = "23.05"; # Did you read the comment?
}
