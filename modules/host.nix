{
  inputs,
  config,
  env,
  colors,
  colorHelpers,
  ...
}:
let
  lib = inputs.nixpkgs.lib;

  mkPkgs =
    input:
    import input {
      system = env.system;
      config.allowUnfree = true;
    };

  sharedArgs = colorHelpers // {
    inherit
      inputs
      env
      colors
      ;
    pkgs-stable = mkPkgs inputs.nixpkgs-stable;
    pkgs-small = mkPkgs inputs.nixpkgs-small;
  };
in
{
  options.hosts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          username = lib.mkOption {
            type = lib.types.str;
          };
          stateVersion = lib.mkOption {
            type = lib.types.str;
          };
          exclude = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
          };
          nixos = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
          };
          home = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
          };
        };
      }
    );
    default = { };
  };

  config = {
    flake-file.inputs = {
      nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";
      nixpkgs-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";
      home-manager = {
        url = "github:nix-community/home-manager/master";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    };

    flake.nixosConfigurations = lib.mapAttrs (
      name:
      {
        username,
        stateVersion,
        exclude,
        nixos,
        home,
      }:
      let
        specialArgs = sharedArgs // {
          inherit username;
        };
        pick = mods: lib.attrValues (removeAttrs mods exclude);
      in
      lib.nixosSystem {
        inherit specialArgs;
        modules = [
          inputs.home-manager.nixosModules.home-manager
          {
            networking.hostName = lib.mkDefault name;
            system.stateVersion = lib.mkDefault stateVersion;
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = specialArgs;
            home-manager.users.${username} = {
              home.stateVersion = lib.mkDefault stateVersion;
              imports = pick config.home ++ [ home ];
            };
          }
          nixos
        ]
        ++ pick config.nixos;
      }
    ) config.hosts;
  };
}
