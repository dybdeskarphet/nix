{ inputs, ... }:
{
  flake-file.inputs.spicetify-nix = {
    url = "github:Gerg-L/spicetify-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  home.spicetify =
    {
      pkgs,
      config,
      colors,
      stripHash,
      sandbox,
      ...
    }:
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};

      sandboxedSpotify = sandbox.wrap {
        package = config.programs.spicetify.spicedSpotify;
        appId = "com.spotify.Client";
        net = true;
        audio = true;
        mpris = true;
        x11 = true;
        notify = true;
        dbusPolicies."org.mpris.MediaPlayer2.spotify" = "own";
        mkdir = [ "${config.xdg.configHome}/spotify" ];
        ro = [ config.xdg.userDirs.music ];
      };
    in
    {
      imports = [
        inputs.spicetify-nix.homeManagerModules.default
      ];

      programs.spicetify = {
        # Keep false so spicetify-nix does not install unsandboxed spotify
        # alongside sandboxedSpotify; spicedSpotify is still built and wrapped above.
        enable = false;
        theme = spicePkgs.themes.ziro;

        customColorScheme = {
          button = stripHash colors.primary;
          button-active = stripHash colors.primary;
          button-disabled = stripHash colors.surface_container_high;
          card = stripHash colors.surface_container_lowest;
          main = stripHash colors.surface;
          misc = stripHash colors.surface;
          notification = stripHash colors.surface_container_lowest;
          notification-error = stripHash colors.error;
          player = stripHash colors.surface;
          selected-row = stripHash colors.primary;
          shadow = stripHash colors.on_primary;
          sidebar = stripHash colors.surface;
          subtext = stripHash colors.on_surface_variant;
          tab-active = stripHash colors.primary;
          text = stripHash colors.on_surface;
        };
      };

      home.packages = [
        sandboxedSpotify
      ]
      ++ config.programs.spicetify.theme.extraPkgs;
    };
}
