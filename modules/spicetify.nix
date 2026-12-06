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
