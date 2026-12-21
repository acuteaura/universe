{pkgs, ...}: {
  imports = [
    ../_mixins/browsers.nix
    ../_mixins/containers.nix
    ../_mixins/ld.nix
    ../_mixins/mounts.nix

    ../_mixins/user-aurelia.nix

    ./hardware-config.nix
  ];

  # BOOT
  #########################################
  universe.boot = {
    enable = true;
    # Enable once sbctl keys are enrolled on the machine
    secureboot.enable = false;
  };
  boot.plymouth.enable = true;
  boot.tmp.cleanOnBoot = true;
  zramSwap.enable = true;

  boot.zfs.devNodes = "/dev/disk/by-id/";
  boot.zfs.forceImportRoot = false;

  universe = {
    kernel.enable = true;
    desktop-plasma.enable = true;
    amdgpu.enable = true;
    apps.enable = true;
    games.enable = true;
    sunshine = {
      enable = true;
      user = "aurelia";
    };
  };

  environment.systemPackages = with pkgs; [
    (llama-cpp.override {
      rocmSupport = true;
      vulkanSupport = true;
    })
  ];

  # Network
  networking = {
    hostId = "2d9b2b0e";
    hostName = "nuisance";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
