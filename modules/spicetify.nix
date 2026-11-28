{ inputs, ... }:
{
  home.spicetify =
    {
      pkgs,
      config,
      colors,
      colorHelpers,
      sandbox,
      ...
    }:
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
      s = colorHelpers.stripHash;

      sandboxedSpotify = sandbox.wrap (
        { sloth, ... }:
        {
          imports = [
            sandbox.media
            sandbox.caps.net
            sandbox.caps.x11
            sandbox.caps.notify
          ];

          app.package = config.programs.spicetify.spicedSpotify;
          flatpak.appId = "com.spotify.Client";

          dbus.policies."org.mpris.MediaPlayer2.spotify" = "own";

          bubblewrap.bind = {
            rw = [
              (sloth.mkdir "${config.xdg.configHome}/spotify")
            ];
            ro = [
              config.xdg.userDirs.music
            ];
          };
        }
      );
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
          button = s colors.primary;
          button-active = s colors.primary;
          button-disabled = s colors.surface_container_high;
          card = s colors.surface_container_lowest;
          main = s colors.surface;
          misc = s colors.surface;
          notification = s colors.surface_container_lowest;
          notification-error = s colors.error;
          player = s colors.surface;
          selected-row = s colors.primary;
          shadow = s colors.on_primary;
          sidebar = s colors.surface;
          subtext = s colors.on_surface_variant;
          tab-active = s colors.primary;
          text = s colors.on_surface;
        };
      };

      home.packages = [
        sandboxedSpotify
      ]
      ++ config.programs.spicetify.theme.extraPkgs;
    };
}
