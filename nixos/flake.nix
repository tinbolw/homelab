{
  description = "Homelab NixOS guest image";
  inputs.nixpkgs.url = "tarball+https://channels.nixos.org/nixos-26.11/nixexprs.tar.xz";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      mkGuest =
        modules:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [ ./modules/common ] ++ modules;
        };
      template = mkGuest [ ];
    in
    {
      nixosConfigurations = {
        inherit template;
        test-opentofu-nixos = mkGuest [ ./hosts/test-opentofu-nixos/configuration.nix ];
        test-opentofu-nginx = mkGuest [ ./hosts/test-opentofu-nginx/configuration.nix ];
        test-opentofu-nixos2 = mkGuest [ ./hosts/test-opentofu-nixos2/configuration.nix ];
      };
      packages.${system}.qcow2 = import "${nixpkgs}/nixos/lib/make-disk-image.nix" {
        inherit (template) config pkgs;
        inherit (nixpkgs) lib;
        format = "qcow2";
        diskSize = 8192;
        partitionTableType = "legacy";
        baseName = "nixos-template";
      };
    };
}
