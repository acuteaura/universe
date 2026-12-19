_: let
  # Pin to a persistent /dev/disk/by-id/ path so disko cannot accidentally
  # target the Windows drive when device enumeration changes.
  # Find the exact ID on the target machine with: ls -l /dev/disk/by-id/
  targetDisk = "/dev/disk/by-id/REPLACE_WITH_NUISANCE_DISK_ID";
in {
  boot.initrd.availableKernelModules = ["nvme" "thunderbolt" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod" "sr_mod"];
  boot.initrd.kernelModules = ["amdgpu"];
  boot.kernelModules = ["kvm-amd" "coretemp" "nct6775"];
  boot.extraModulePackages = [];

  boot.supportedFilesystems.zfs = true;
  boot.zfs.forceImportRoot = false;

  # Ensure systemd-boot installs into nuisance's own ESP on targetDisk
  # (never touching the existing Windows ESP on the other drive).
  boot.loader.efi.efiSysMountPoint = "/boot";

  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  services.fwupd.enable = true;

  disko = {
    devices = {
      disk = {
        main = {
          device = targetDisk;
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              esp = {
                # Explicit GPT partition label so disko mounts /boot strictly
                # from /dev/disk/by-partlabel/nuisance-esp on targetDisk.
                label = "nuisance-esp";
                size = "1G";
                type = "EF00";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  extraArgs = ["-n" "NBOOT"];
                  mountpoint = "/boot";
                  mountOptions = ["umask=0077"];
                };
              };
              root = {
                label = "nuisance-zfs";
                size = "100%";
                content = {
                  type = "zfs";
                  pool = "nuisance";
                };
              };
            };
          };
        };
      };

      zpool.nuisance = {
        type = "zpool";
        rootFsOptions = {
          encryption = "aes-256-gcm";
          keyformat = "passphrase";
          keylocation = "prompt";
          mountpoint = "none";
          compression = "zstd";
          acltype = "posixacl";
          xattr = "sa";
        };
        options.ashift = "12";
        datasets = {
          "root" = {
            type = "zfs_fs";
            options.mountpoint = "legacy";
            mountpoint = "/";
          };
          "nix" = {
            type = "zfs_fs";
            options.mountpoint = "legacy";
            mountpoint = "/nix";
          };
          "home" = {
            type = "zfs_fs";
            options.mountpoint = "legacy";
            mountpoint = "/home";
          };
        };
      };
    };
  };
}
