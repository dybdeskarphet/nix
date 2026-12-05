{ ... }:
{
  home.foot =
    {
      pkgs,
      colors,
      stripHash,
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
            foreground = stripHash colors.on_surface;
            background = stripHash colors.background;

            regular0 = stripHash colors.surface_container_high;
            regular1 = stripHash colors.red;
            regular2 = stripHash colors.green;
            regular3 = stripHash colors.yellow;
            regular4 = stripHash colors.blue;
            regular5 = stripHash colors.magenta;
            regular6 = stripHash colors.cyan;
            regular7 = stripHash colors.on_surface_variant;

            bright0 = stripHash colors.outline;
            bright1 = stripHash colors.red;
            bright2 = stripHash colors.green;
            bright3 = stripHash colors.yellow;
            bright4 = stripHash colors.blue;
            bright5 = stripHash colors.magenta;
            bright6 = stripHash colors.cyan;
            bright7 = stripHash colors.on_background;

            alpha = 0.90;
            alpha-mode = "matching";

            jump-labels = "${stripHash colors.background} ${stripHash colors.yellow}";
            urls = stripHash colors.cyan;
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
