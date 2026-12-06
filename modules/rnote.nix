{ ... }:
{
  home.rnote =
    {
      pkgs,
      lib,
      config,
      colors,
      colorHelpers,
      ...
    }:
    let
      toRgba =
        hex:
        let
          rgb = colorHelpers.hexToRgb hex;
        in
        {
          r = rgb.r / 255.0;
          g = rgb.g / 255.0;
          b = rgb.b / 255.0;
          a = 1.0;
        };

      toTuple =
        hex:
        let
          c = toRgba hex;
        in
        lib.hm.gvariant.mkTuple [
          c.r
          c.g
          c.b
          c.a
        ];

      transparent = lib.hm.gvariant.mkTuple [
        0.0
        0.0
        0.0
        0.0
      ];
    in
    {
      home.packages = [ pkgs.rnote ];

      # Dconf Settings {{{
      dconf.settings."com/github/flxzt/rnote" = {
        active-stroke-color = toTuple colors.on_surface;
        active-fill-color = transparent;

        colorpicker-color-1 = toTuple colors.background;
        colorpicker-color-2 = toTuple colors.on_surface;
        colorpicker-color-3 = transparent;
        colorpicker-color-4 = toTuple colors.magenta;
        colorpicker-color-5 = toTuple colors.cyan;
        colorpicker-color-6 = toTuple colors.green;
        colorpicker-color-7 = toTuple colors.yellow;
        colorpicker-color-8 = toTuple colors.blue;
        colorpicker-color-9 = toTuple colors.red;

        document-config-preset = builtins.toJSON {
          layout = "fixed_size";
          background = {
            color = toRgba colors.background;
            pattern = "grid";
            pattern_color = toRgba colors.surface_container;
            pattern_size = [
              27.0
              27.0
            ];
          };
          format = {
            dpi = 96.0;
            orientation = "portrait";
            width = 793.701;
            height = 1122.52;
            border_color = toRgba colors.surface_container;
            show_borders = true;
            show_origin_indicator = true;
          };
        };

        engine-config = builtins.toJSON {
          pens_config = {
            shortcuts = {
              stylus_primary_button = {
                change_pen_style = {
                  style = "eraser";
                  mode = "temporary";
                };
              };
              stylus_secondary_button = {
                change_pen_style = {
                  style = "tools";
                  mode = "disabled";
                };
              };
            };
          };
        };
      };
      # }}}

      programs.yazi.settings = lib.mkIf config.programs.yazi.enable {
        opener.open_handwriting_rnote = [
          {
            run = "rnote %s";
            desc = "Open document with Rnote";
            orphan = true;
          }
        ];

        open.prepend_rules = [
          {
            url = "*.rnote";
            use = "open_handwriting_rnote";
          }
        ];
      };
    };
}

# -- vim: fdm=marker fdl=0
