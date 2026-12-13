{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  inputs.disko.url = "github:nix-community/disko";
  inputs.disko.inputs.nixpkgs.follows = "nixpkgs";
  inputs.nix-mineral.url = "github:cynicsketch/nix-mineral/v0.5.0-alpha";
  inputs.sops-nix.url = "github:Mic92/sops-nix";
  inputs.sops-nix.inputs.nixpkgs.follows = "nixpkgs";

  outputs =
    {
      nixpkgs,
      disko,
      nix-mineral,
      sops-nix,
      ...
    }@inputs:
    {
      nixosConfigurations.hetzner-cloud = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          disko.nixosModules.disko
          ./configuration.nix
        ];
      };
      nixosConfigurations.hetzner-cloud-aarch64 = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        modules = [
          disko.nixosModules.disko
          ./configuration.nix
        ];
      };

      # Use this for all other targets
      # nixos-anywhere --flake .#generic --generate-hardware-config nixos-generate-config ./hardware-configuration.nix <hostname>
      nixosConfigurations.generic = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          disko.nixosModules.disko
          ./configuration.nix
          ./hardware-configuration.nix
        ];
      };

      nixosConfigurations.laptop-generic = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          nix-mineral.nixosModules.nix-mineral
          disko.nixosModules.disko
          ./configuration.nix
          ./hardware-configuration.nix
        ];
      };

      # Slightly experimental: Like generic, but with nixos-facter (https://github.com/nix-community/nixos-facter)
      # nixos-anywhere --flake .#generic-nixos-facter --generate-hardware-config nixos-facter ./hosts/generic/facter.json <hostname>
      # Uses nixpkgs' built-in hardware.facter (nixos-facter-modules is deprecated/upstreamed).
      nixosConfigurations.generic-nixos-facter = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          disko.nixosModules.disko
          ./configuration.nix
          {
            hardware.facter.reportPath =
              if builtins.pathExists ./hosts/generic/facter.json then
                ./hosts/generic/facter.json
              else
                throw "Have you forgotten to run nixos-anywhere with `--generate-hardware-config nixos-facter ./hosts/generic/facter.json`?";
          }
        ];
      };


      # nixos-anywhere --flake .#laptop --generate-hardware-config nixos-facter ./hosts/laptop/facter.json <hostname>
      # facter.json is committed per host, so later rebuilds/updates don't need to regenerate it.
      nixosConfigurations.laptop = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          nix-mineral.nixosModules.nix-mineral
          disko.nixosModules.disko
          sops-nix.nixosModules.sops
          ./configuration.nix
          ./hosts/laptop/default.nix
          {
            hardware.facter.reportPath = ./hosts/laptop/facter.json;
          }
        ];
      };


    };
}
