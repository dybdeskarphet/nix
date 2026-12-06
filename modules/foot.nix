{ ... }:
{
  home.foot =
    {
      pkgs,
      colors,
      colorHelpers,
      ...
    }:
    {
      programs.foot = {
        enable = true;
        server.enable = true;

        settings = {
          # Main & Colors {{{
          main = {
            term = "foot";
            font = "monospace:size=10";
            font-size-adjustment = 1.0;
            box-drawings-uses-font-glyphs = "no";
            pad = "0x0";
            bold-text-in-bright = "no";
            word-delimiters = " ,│`|:\\\"'()[]{}<>";
          };

          colors-dark = {
            foreground = colorHelpers.stripHash colors.on_surface;
            background = colorHelpers.stripHash colors.background;

            regular0 = colorHelpers.stripHash colors.surface_container_high;
            regular1 = colorHelpers.stripHash colors.red;
            regular2 = colorHelpers.stripHash colors.green;
            regular3 = colorHelpers.stripHash colors.yellow;
            regular4 = colorHelpers.stripHash colors.blue;
            regular5 = colorHelpers.stripHash colors.magenta;
            regular6 = colorHelpers.stripHash colors.cyan;
            regular7 = colorHelpers.stripHash colors.on_surface_variant;

            bright0 = colorHelpers.stripHash colors.outline;
            bright1 = colorHelpers.stripHash colors.red;
            bright2 = colorHelpers.stripHash colors.green;
            bright3 = colorHelpers.stripHash colors.yellow;
            bright4 = colorHelpers.stripHash colors.blue;
            bright5 = colorHelpers.stripHash colors.magenta;
            bright6 = colorHelpers.stripHash colors.cyan;
            bright7 = colorHelpers.stripHash colors.on_background;

            alpha = 0.90;
            alpha-mode = "matching";

            jump-labels = "${colorHelpers.stripHash colors.background} ${colorHelpers.stripHash colors.yellow}";
            urls = colorHelpers.stripHash colors.cyan;
          };
          # }}}

          # Behavior & Keybindings {{{
          scrollback = {
            lines = 2000;
            multiplier = 3.0;
            indicator-position = "none";
          };

          url = {
            launch = "${pkgs.xdg-utils}/bin/xdg-open \${url}";
            osc8-underline = "always";
          };

          cursor = {
            style = "block";
            unfocused-style = "hollow";
            blink = "yes";
          };

          tweak = {
            box-drawing-solid-shades = "no";
            grapheme-shaping = "yes";
            dim-amount = 1.0;
          };

          bell = {
            system = "yes";
            urgent = "yes";
            notify = "no";
            visual = "no";
            command = "${pkgs.libpulseaudio}/bin/paplay ${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop/stereo/bell.oga";
          };

          key-bindings = {
            show-urls-copy = "Control+Shift+y";
          };
          # }}}
        };
      };
    };
}

# -- vim: fdm=marker fdl=0
