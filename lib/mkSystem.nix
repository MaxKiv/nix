{
  inputs,
  self,
}: {
  hostname,
  username ? "max",
  email ? "max@kivits.top",
  system ? "x86_64-linux",
  modules ? [],
  role ? "generic",
}: let
  pkgs = import inputs.nixpkgs {
    inherit system;

    config.allowUnfree = true;

    # Required for zotero, remove next time you see this
    config.permittedInsecurePackages = [
      "firefox-esr-140-bin-unwrapped-140.17.0esr"
    ];

    overlays = [
      self.overlays.default.modifications
      self.overlays.default.additions
      # self.overlays.dolphin
    ];
  };

  lib = pkgs.lib;

  sshKeys = import (self + "/lib/ssh.nix");
in
  inputs.nixpkgs.lib.nixosSystem {
    inherit system;

    specialArgs = {
      inherit inputs hostname username system self email sshKeys role lib;
      inherit (inputs) home-manager;
    };

    modules =
      modules
      ++ [
        # Global nixpkgs config
        {
          nixpkgs = {
            inherit pkgs;
            hostPlatform = system;
          };
        }

        # Base configuration
        ../hosts/${hostname}
        ../users
        ../modules/core
        ../modules/network
        ../modules/stylix

        # Home Manager
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = {inherit inputs;};
          };
        }
      ]
      ++ lib.optionals (role != "server") [
        ../modules/dev
        ../modules/apps
        ../modules/hardware
        ../modules/virtualisation
      ];
  }
