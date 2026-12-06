{ inputs, lib, ... }:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    (lib.mkAliasOptionModule [ "nixos" ] [ "flake" "modules" "nixos" ])
    (lib.mkAliasOptionModule [ "home" ] [ "flake" "modules" "homeManager" ])
  ];

  options.env = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = import "${inputs.private}/env.nix";
    readOnly = true;
  };

  config = {
    systems = [ "x86_64-linux" ];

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
  };
}
