{
  pkgs,
  lib,
  config,
  ...
}: {
  options.universe.base.enable = with lib; mkEnableOption "Enable base system configuration" // {default = true;};

  config = lib.mkIf config.universe.base.enable {
    boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_6_18;
    time.timeZone = lib.mkDefault "Europe/Berlin";
    systemd.coredump.enable = lib.mkDefault true;
    zramSwap.enable = lib.mkDefault true;
    i18n.defaultLocale = "en_US.UTF-8";

    networking.networkmanager.enable = lib.mkDefault true;
    networking.nftables.enable = lib.mkDefault true;
    networking.firewall.enable = lib.mkDefault true;
    services.resolved.enable = lib.mkDefault true;
    services.tailscale = {
      enable = lib.mkDefault true;
      openFirewall = lib.mkDefault true;
      useRoutingFeatures = lib.mkDefault "client";
    };
    networking.firewall.trustedInterfaces = ["tailscale*"];

    programs.nix-index = {
      enable = lib.mkDefault true;
      enableFishIntegration = lib.mkDefault true;
    };
    programs.command-not-found.enable = lib.mkDefault false;

    services.openssh = {
      enable = lib.mkDefault true;
      # require public key authentication for better security
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "yes";
        KexAlgorithms = lib.mkDefault [
          "mlkem768x25519-sha256"
          "sntrup761x25519-sha512"
          "sntrup761x25519-sha512@openssh.com"
        ];
      };
    };

    programs.gnupg.agent.enable = lib.mkDefault true;

    programs.fish = {
      enable = lib.mkDefault true;
      vendor = {
        functions.enable = lib.mkDefault true;
        completions.enable = lib.mkDefault true;
      };
      shellAliases = {};
    };
    programs.zoxide = {
      enable = lib.mkDefault true;
      enableFishIntegration = lib.mkDefault true;
    };

    # Configure Nix itself
    nix.settings.experimental-features = lib.mkDefault [
      "nix-command"
      "flakes"
    ];
    nix.settings.extra-substituters = [
      "https://f003.backblazeb2.com/file/cache-nullvoid-space"
    ];
    nix.settings.extra-trusted-public-keys = [
      "cache.nullvoid.space-1:pAkNMD97vGB4xbqjJvdvAysNpNOOyvwAere4ZovYyks="
    ];
    nix.package = lib.mkDefault pkgs.lix;

    environment.systemPackages = with pkgs; [
      age
      alejandra
      attic-client
      btop
      cryptsetup
      curl
      dig
      file
      git
      gnupg
      hdparm
      htop
      lzip
      ncdu
      neovim
      nil
      openssl
      p7zip
      pv
      restic
      sbctl
      socat
      sshfs
      tmux
      tpm2-tools
      unar
      wget
      zstd

      # filesystem tools
      btrfs-progs
      e2fsprogs
      exfatprogs
      f2fs-tools
      ntfs3g

      nix-output-monitor

      bat
      dust
      eza
      fd
      fzf
      ripgrep
      sd
      zellij

      ghostty.terminfo
    ];
  };
}
