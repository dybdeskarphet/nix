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
      colorHelpers,
      ...
    }:
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      imports = [
        inputs.spicetify-nix.homeManagerModules.default
      ];

      programs.spicetify = {
        # Keep false so spicetify-nix does not install unsandboxed spotify
        # alongside the sandboxed package; spicedSpotify is still built below.
        enable = false;
        theme = spicePkgs.themes.ziro;

        customColorScheme = {
          button = colorHelpers.stripHash colors.primary;
          button-active = colorHelpers.stripHash colors.primary;
          button-disabled = colorHelpers.stripHash colors.surface_container_high;
          card = colorHelpers.stripHash colors.surface_container_lowest;
          main = colorHelpers.stripHash colors.surface;
          misc = colorHelpers.stripHash colors.surface;
          notification = colorHelpers.stripHash colors.surface_container_lowest;
          notification-error = colorHelpers.stripHash colors.error;
          player = colorHelpers.stripHash colors.surface;
          selected-row = colorHelpers.stripHash colors.primary;
          shadow = colorHelpers.stripHash colors.on_primary;
          sidebar = colorHelpers.stripHash colors.surface;
          subtext = colorHelpers.stripHash colors.on_surface_variant;
          tab-active = colorHelpers.stripHash colors.primary;
          text = colorHelpers.stripHash colors.on_surface;
        };
      };

      home.packages = [
        (config.lib.sandbox.wrap (
          { sloth, ... }:
          {
            app.package = config.programs.spicetify.spicedSpotify;
            flatpak.appId = "com.spotify.Client";
            dbus.policies = {
              "org.freedesktop.Notifications" = "talk";
              "org.mpris.MediaPlayer2.spotify" = "own";
            };
            bubblewrap = {
              network = true;
              sockets = {
                pulse = true;
                pipewire = true;
                x11 = true;
              };
              bind.ro = [ config.xdg.userDirs.music ];
              bind.rw = [ (sloth.mkdir "${config.xdg.configHome}/spotify") ];
            };
          }
        ))
      ]
      ++ config.programs.spicetify.theme.extraPkgs;
    };
}
