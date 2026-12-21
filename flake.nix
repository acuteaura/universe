{
  description = "aurelia's universe flake";

  nixConfig = {
    extra-substituters = [
      "https://cdn-cache.nullvoid.space"
    ];
    extra-trusted-public-keys = [
      "cache.nullvoid.space-1:pAkNMD97vGB4xbqjJvdvAysNpNOOyvwAere4ZovYyks="
    ];
  };

  inputs = {
    # base imports
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # platform
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        rust-overlay.follows = "rust-overlay";
      };
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # utils
    flake-utils.url = "github:numtide/flake-utils";
    quadlet.url = "github:SEIAROTg/quadlet-nix";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.7.0";
    # tools and apps
    helium = {
      url = "github:schembriaiden/helium-browser-nix-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        utils.follows = "flake-utils";
      };
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # everything runs on cyberacme
    cyacrt = {
      url = "github:makethisright/cy";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    home-manager,
    nix-flatpak,
    ...
  }: let
    packageOverlay = final: prev: let
      inherit (final.stdenv.hostPlatform) system;
    in {
      michroma = prev.callPackage ./packages/michroma.nix {};
      nix-snowflake-rainbow = prev.callPackage ./packages/nix-snowflake-rainbow.nix {};
      lix-snowflake = prev.callPackage ./packages/lix-snowflake.nix {};
    };
    nixpkgsConfig = import ./nixpkgs-config.nix {
      inherit (nixpkgs.lib) getName;
      extraOverlays = [
        packageOverlay
        inputs.helium.overlays.default
      ];
    };

    baseSystem = import ./util/basesystem.nix {
      inherit
        nixpkgs
        home-manager
        nixpkgsConfig
        ;
      inherit (self.nixosModules) constants universe;
    };
  in
    {
      nixosConfigurations = {
        chariot = baseSystem {
          nixos-imports = [
            ./systems/chariot
            inputs.nix-flatpak.nixosModules.nix-flatpak
            inputs.lanzaboote.nixosModules.lanzaboote
            inputs.quadlet.nixosModules.quadlet
          ];
          home-manager-imports = [
            ./home-manager/shell.nix
            ./home-manager/desktop.nix
            inputs.nix-flatpak.homeManagerModules.nix-flatpak
          ];
        };
        nuisance = baseSystem {
          nixos-imports = [
            ./systems/nuisance
            inputs.disko.nixosModules.disko
            inputs.nix-flatpak.nixosModules.nix-flatpak
            inputs.lanzaboote.nixosModules.lanzaboote
            inputs.quadlet.nixosModules.quadlet
          ];
          home-manager-imports = [
            ./home-manager/shell.nix
            ./home-manager/desktop.nix
            inputs.nix-flatpak.homeManagerModules.nix-flatpak
          ];
        };
        sirpinski = baseSystem {
          nixos-imports = [
            nixpkgsConfig
            self.nixosModules.universe
            inputs.quadlet.nixosModules.quadlet
            inputs.disko.nixosModules.disko
            ./systems/sirpinski
          ];
        };
        perimeter = baseSystem {
          nixos-imports = [
            nixpkgsConfig
            self.nixosModules.universe
            inputs.disko.nixosModules.disko
            inputs.cyacrt.nixosModules.default
            ./systems/perimeter
          ];
        };
        outpost = baseSystem {
          nixos-imports = [
            nixpkgsConfig
            self.nixosModules.universe
            inputs.disko.nixosModules.disko
            inputs.cyacrt.nixosModules.default
            ./systems/outpost
          ];
        };
        cryo = baseSystem {
          nixos-imports = [
            nixpkgsConfig
            self.nixosModules.universe
            inputs.disko.nixosModules.disko
            inputs.cyacrt.nixosModules.default
            ./systems/cryo
          ];
        };
        bootstrap = baseSystem {
          nixos-imports = [
            nixpkgsConfig
            self.nixosModules.universe
            inputs.quadlet.nixosModules.quadlet
            ./systems/bootstrap
          ];
        };
      };
      homeConfigurations = let
        nix-flatpak-module = nix-flatpak.homeManagerModules.nix-flatpak;
      in {
        shell-x86_64-linux = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          modules = [
            (import ./util/basehmuser.nix {
              home-manager-imports = [
                nixpkgsConfig
                nix-flatpak-module
                ./home-manager/shell.nix
              ];
              home-manager-username = "aurelia";
              home-manager-homedir = "/home/aurelia";
            })
          ];
        };
        desktop-x86_64-linux = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          modules = [
            (import ./util/basehmuser.nix {
              home-manager-imports = [
                nixpkgsConfig
                nix-flatpak-module
                ./home-manager/shell.nix
                ./home-manager/fonts.nix
                ./home-manager/desktop.nix
                ./home-manager/zed.nix
              ];
              home-manager-username = "aurelia";
              home-manager-homedir = "/home/aurelia";
            })
          ];
        };
        shell-aarch64-darwin = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.aarch64-darwin;
          modules = [
            (import ./util/basehmuser.nix {
              home-manager-imports = [
                nixpkgsConfig
                ./home-manager/shell.nix
                ./home-manager/fonts.nix
                ./home-manager/zed.nix
              ];
              home-manager-username = "aurelia";
              home-manager-homedir = "/Users/aurelia";
            })
          ];
        };
      };
      nixosModules = {
        constants = import ./constants;
        universe = import ./modules;
      };
    }
    // inputs.flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = import nixpkgs {
          inherit system;
          inherit (nixpkgsConfig.nixpkgs) config overlays;
        };
      in {
        formatter = pkgs.alejandra;

        apps.lint = {
          type = "app";
          program = "${pkgs.writeShellScript "lint" ''
            ${pkgs.statix}/bin/statix check "$@"
            ${pkgs.deadnix}/bin/deadnix --no-lambda-arg --no-lambda-pattern-names "$@"
          ''}";
        };

        apps.nixos-rebuild-ng = {
          type = "app";
          program = pkgs.lib.getExe pkgs.nixos-rebuild-ng;
        };

        apps.niks3 = {
          type = "app";
          program = pkgs.lib.getExe pkgs.niks3;
        };

        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            alejandra
            statix
            deadnix
            nixfmt
          ];
        };
      }
    );
}
