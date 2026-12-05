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
      colorHelpers
      ;
    pkgs-stable = mkPkgs inputs.nixpkgs-stable;
    pkgs-small = mkPkgs inputs.nixpkgs-small;
  };

  nixosMods = config.flake.modules.nixos or { };
  homeMods = config.flake.modules.homeManager or { };

  mkHost =
    {
      username,
      features,
      nixosModules ? [ ],
      homeModules ? [ ],
    }:
    let
      specialArgs = sharedArgs // {
        inherit username;
      };
      pick = mods: map (f: mods.${f} or { }) features;
    in
    lib.nixosSystem {
      inherit specialArgs;
      modules = [
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.extraSpecialArgs = specialArgs;
          home-manager.users.${username}.imports = pick homeMods ++ homeModules;
        }
      ]
      ++ pick nixosMods
      ++ nixosModules;
    };
in
{
  flake.nixosConfigurations.v15g3aba = mkHost (import ../hosts/v15g3aba);
}
