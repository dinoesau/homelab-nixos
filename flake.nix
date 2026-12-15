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
