{ inputs, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    (inputs.nixpkgs.lib.mkAliasOptionModule [ "nixos" ] [ "flake" "modules" "nixos" ])
    (inputs.nixpkgs.lib.mkAliasOptionModule [ "home" ] [ "flake" "modules" "homeManager" ])
  ];

  systems = [ "x86_64-linux" ];
  _module.args.env = import "${inputs.private}/env.nix";

  flake-file = {
    description = "Dybdeskarphet NixOS";
    inputs = {
      nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
      flake-file.url = "github:vic/flake-file";
      import-tree.url = "github:vic/import-tree";
      private = {
        url = "git+ssh://git@github.com/dybdeskarphet/nix-private";
        flake = false;
      };
    };
  };
}
