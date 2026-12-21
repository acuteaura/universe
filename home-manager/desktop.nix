{
  lib,
  pkgs,
  ...
}: {
  imports = [
    #./creative.nix
    ./flatpak.nix
    ./zed.nix
  ];

  home.packages = with pkgs; [
    (discord.override {
      withOpenASAR = true;
      withVencord = true;
    })

    cryptsetup
    curl
    dig
    easyeffects
    ffmpeg
    file
    fish
    foliate
    ghostty
    git
    gnugrep
    gnumake
    gnupg
    gnused
    gparted
    htop
    insync
    keepassxc
    llvm
    moonlight-qt
    ocs-url
    openssl
    python3
    python3Packages.pip
    python3Packages.virtualenv
    scrcpy
    # seadrive-fuse-3.0.26 is marked broken in nixpkgs
    #seafile-client
    #seadrive-gui
    sshfs
    teams-for-linux
    tuba
    usbutils
    uv
    (writeShellScriptBin "hf" ''
      exec ${lib.getExe' pkgs.uv "uvx"} --from huggingface_hub hf "$@"
    '')
    via
    vivaldi
    vlc
    vscode
    wget
    #(ytmdesktop.override {commandLineArgs = "--password-store=gnome-libsecret";})

    #fooyin

    # (wrapOBS {
    #   plugins = with pkgs.obs-studio-plugins; [
    #     obs-vaapi
    #     obs-vkcapture
    #     obs-gstreamer
    #     obs-pipewire-audio-capture
    #   ];
    # })
  ];

  home.sessionPath = [
    "$HOME/.local/bin"
  ];
}
