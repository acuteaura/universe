{
  lib,
  pkgs,
  ...
}: {
  home.packages = with pkgs;
    [
      (azure-cli.withExtensions [])
      act
      age
      age-plugin-yubikey
      android-tools
      attic-client
      atuin
      bandwhich
      bat
      binwalk
      bun
      btop
      chezmoi
      cilium-cli
      claude-agent-acp
      claude-code
      clusterctl
      deno
      devbox
      direnv
      dust
      exiftool
      eza
      fastfetch
      fd
      ffmpeg
      fly
      fzf
      gh
      git-annex
      github-copilot-cli
      go
      gopls
      hcloud
      helm-docs
      hyfetch
      imagemagick
      iperf
      jq
      just
      k9s
      kind
      kubectl
      kubectx
      kubelogin
      kubernetes-helm
      kustomize
      lima
      lzip
      macchina
      micro
      #minikube
      minisign
      ncdu
      neovim
      nil
      nix-output-monitor
      nmap
      nodejs_26
      nushell
      opentofu
      p7zip
      pgo-client
      rclone
      restic
      ripgrep
      rustup
      sd
      semgrep
      socat
      sops
      sqlite
      starship
      syncthing
      talosctl
      tcpdump
      tmux
      tshark
      typst
      uutils-coreutils
      whois
      yq-go
      yt-dlp
      zellij
      zstd
    ]
    ++ lib.optionals pkgs.stdenv.isDarwin [
      bash
      qemu
      fish

      colima
      docker-client
      docker-buildx
      docker-credential-helpers
    ]
    ++ lib.optionals pkgs.stdenv.isLinux [
      distrobox

      # hardware tools
      dmidecode
      pciutils
      powertop
      s-tui
      stress
      usbutils
      hdparm
    ];

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
    enableZshIntegration = true;
  };

  nix.package = lib.mkDefault pkgs.lix;
  nix.settings.experimental-features = lib.mkDefault [
    "nix-command"
    "flakes"
  ];
}
