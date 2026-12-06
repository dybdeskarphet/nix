{ ... }:
{
  home.swayimg =
    {
      lib,
      config,
      colors,
      ...
    }:
    {
      programs.swayimg = {
        enable = true;
        initLua = ''
          local palette = {
            background = "${colors.background}",
            surface = "${colors.surface}",
            surface_container = "${colors.surface_container}",
            surface_container_high = "${colors.surface_container_high}",
            surface_container_lowest = "${colors.surface_container_lowest}",
            primary = "${colors.primary}",
            secondary = "${colors.secondary}",
            tertiary = "${colors.tertiary}",
            on_surface = "${colors.on_surface}",
            outline = "${colors.outline}",
          }
        ''
        + builtins.readFile ./init.lua;
      };

      programs.yazi.settings = lib.mkIf config.programs.yazi.enable {
        opener.open_img = [
          {
            run = "swayimg %s";
            desc = "Open image";
            orphan = true;
          }
        ];
      };
    };
}
