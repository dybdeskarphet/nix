{
  inputs,
  config,
  colorHelpers,
  colors,
  ...
}:
let
  lib = inputs.nixpkgs.lib;

  env = import "${inputs.private}/env.nix";

  pkgs-stable = import inputs.nixpkgs-stable {
    system = env.system;
    config.allowUnfree = true;
  };

  pkgs-small = import inputs.nixpkgs-small {
    system = env.system;
    config.allowUnfree = true;
  };

  isTruthy =
    v:
    if builtins.isBool v then
      v
    else if v == null then
      false
    else if builtins.isList v then
      v != [ ]
    else if builtins.isString v then
      v != ""
    else if builtins.isAttrs v then
      v != { }
    else
      true;

  mkRequire = feature: cond: option: {
    assertion = isTruthy cond;
    message = "${feature} needs ${option} to be enabled";
  };

  mkWarn =
    feature: cond: option:
    lib.optional (!(isTruthy cond)) "${feature}: ${option} is disabled, skipping integration";

  wrapFeature =
    mods: f:
    let
      mod = mods.${f} or { };
    in
    if builtins.isFunction mod then
      lib.setFunctionArgs (
        args:
        mod (
          args
          // {
            require = mkRequire f;
            warn = mkWarn f;
          }
        )
      ) (builtins.functionArgs mod)
    else
      mod;

  sharedArgs = colorHelpers // {
    inherit
      inputs
      env
      colors
      colorHelpers
      pkgs-stable
      pkgs-small
      ;
    rgba = colorHelpers.hexToRgba;
    require = mkRequire "unknown";
    warn = mkWarn "unknown";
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
      combinedArgs = sharedArgs // {
        inherit username;
      };

      missingSandbox = lib.filter (
        f:
        let
          mod = homeMods.${f} or null;
        in
        builtins.isFunction mod
        && (builtins.functionArgs mod) ? sandbox
        && !(builtins.elem "sandbox" features)
      ) features;
    in
    assert lib.assertMsg (
      missingSandbox == [ ]
    ) "Features (${lib.concatStringsSep ", " missingSandbox}) require 'sandbox' in host features";
    lib.nixosSystem {
      specialArgs = combinedArgs;
      modules = [
        inputs.home-manager.nixosModules.home-manager
        {
          system.stateVersion = "25.11";
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = combinedArgs;
            users.${username} = {
              home.stateVersion = "25.11";
              imports = map (wrapFeature homeMods) features ++ homeModules;
            };
          };
        }
      ]
      ++ map (wrapFeature nixosMods) features
      ++ nixosModules;
    };
in
{
  _module.args = {
    inherit env;
  };

  flake.nixosConfigurations.v15g3aba = mkHost (import ../hosts/v15g3aba);
}
