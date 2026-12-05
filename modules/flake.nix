{ inputs, ... }:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
    inputs.flake-file.flakeModules.default
    (inputs.nixpkgs.lib.mkAliasOptionModule [ "nixos" ] [ "flake" "modules" "nixos" ])
    (inputs.nixpkgs.lib.mkAliasOptionModule [ "home" ] [ "flake" "modules" "homeManager" ])
  ];

  systems = [ "x86_64-linux" ];

  flake-file = {
    description = "Dybdeskarphet NixOS";
    outputs = ''
      inputs:
      inputs.flake-parts.lib.mkFlake
        {
          inherit inputs;
          specialArgs.env = import "''${inputs.private}/env.nix";
        }
        (inputs.import-tree ./modules)
    '';

    inputs = {
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
      nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";
      nixpkgs-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";
      flake-file.url = "github:vic/flake-file";
      import-tree.url = "github:vic/import-tree";
      flake-parts = {
        url = "github:hercules-ci/flake-parts";
        inputs.nixpkgs-lib.follows = "nixpkgs";
      };
      home-manager = {
        url = "github:nix-community/home-manager/master";
        inputs.nixpkgs.follows = "nixpkgs";
      };
      private = {
        url = "git+ssh://git@github.com/dybdeskarphet/nix-private";
        flake = false;
      };
    };
  };
}
