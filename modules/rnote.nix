{ ... }:
{
  home.rnote =
    {
      pkgs,
      lib,
      config,
      sandbox,
      ...
    }:
    let
      c = r: g: b: a: [
        (r / 255.0)
        (g / 255.0)
        (b / 255.0)
        a
      ];

      # Sandbox {{{
      sandboxedRnote = sandbox.wrap (
        { sloth, ... }:
        {
          imports = [ sandbox.offline ];

          app = {
            package = pkgs.rnote;
            binPath = "bin/rnote";
          };
          flatpak.appId = "com.github.flxzt.rnote";

          bubblewrap.bind.rw = [
            (sloth.mkdir "${config.xdg.configHome}/rnote")
            (sloth.mkdir "${config.xdg.dataHome}/rnote")
            config.xdg.userDirs.documents
            config.xdg.userDirs.download
            config.xdg.userDirs.pictures
          ];
        }
      );
      # }}}
    in
    {
      home.packages = [ sandboxedRnote ];

      # Dconf Settings {{{
      dconf.settings."com/github/flxzt/rnote" = {
        active-stroke-color = lib.hm.gvariant.mkTuple (c 249 245 215 1.0);
        active-fill-color = lib.hm.gvariant.mkTuple [
          0.0
          0.0
          0.0
          0.0
        ];

        colorpicker-color-1 = lib.hm.gvariant.mkTuple (c 29 32 33 1.0);
        colorpicker-color-2 = lib.hm.gvariant.mkTuple (c 249 245 215 1.0);
        colorpicker-color-3 = lib.hm.gvariant.mkTuple [
          0.0
          0.0
          0.0
          0.0
        ];
        colorpicker-color-4 = lib.hm.gvariant.mkTuple (c 211 134 155 1.0);
        colorpicker-color-5 = lib.hm.gvariant.mkTuple (c 131 165 152 1.0);
        colorpicker-color-6 = lib.hm.gvariant.mkTuple (c 142 192 124 1.0);
        colorpicker-color-7 = lib.hm.gvariant.mkTuple (c 250 189 47 1.0);
        colorpicker-color-8 = lib.hm.gvariant.mkTuple (c 254 128 25 1.0);
        colorpicker-color-9 = lib.hm.gvariant.mkTuple (c 251 73 52 1.0);

        document-config-preset = builtins.toJSON {
          layout = "fixed_size";
          background = {
            color = {
              r = 0.082;
              g = 0.075;
              b = 0.067;
              a = 1.0;
            };
            pattern = "grid";
            pattern_color = {
              r = 0.133;
              g = 0.122;
              b = 0.114;
              a = 1.0;
            };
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
            border_color = {
              r = 0.133;
              g = 0.122;
              b = 0.114;
              a = 1.0;
            };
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
