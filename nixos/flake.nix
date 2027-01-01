{
  description = "Homelab NixOS guest image";
  inputs = {
    nixpkgs.url = "tarball+https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, sops-nix, ... }:
    let
      system = "x86_64-linux";
      mkGuest =
        modules:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./modules/common
            sops-nix.nixosModules.sops
          ]
          ++ modules;
        };
      template = mkGuest [ ];
    in
    {
      nixosConfigurations = {
        inherit template;
        postgresql = mkGuest [ ./hosts/postgresql/configuration.nix ];
      };
      packages.${system}.qcow2 = import "${nixpkgs}/nixos/lib/make-disk-image.nix" {
        inherit (template) config pkgs;
        inherit (nixpkgs) lib;
        format = "qcow2-compressed";
        deterministic = true;
        copyChannel = false;
        diskSize = 8192;
        partitionTableType = "legacy+gpt";
        baseName = "nixos-template";
      };
    };
}
