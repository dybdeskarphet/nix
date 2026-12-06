{ ... }:
{
  # NixOS {{{
  nixos.hyprlock =
    { ... }:
    {
      security.pam.services.hyprlock = { };
    };
  # }}}

  # Home Manager {{{
  home.hyprlock =
    {
      config,
      env,
      colors,
      colorHelpers,
      ...
    }:
    {
      programs.hyprlock = {
        enable = true;

        settings = {
          general = {
            hide_cursor = true;
            ignore_empty_input = true;
          };

          animations = {
            enabled = true;
            bezier = "ease, 0.25, 0.1, 0.25, 1.0";
            animation = [
              "fadeIn, 1, 3, ease"
              "fadeOut, 1, 2, ease"
              "inputFieldDots, 1, 2, ease"
            ];
          };

          background = [
            {
              monitor = "";
              path = "${config.home.homeDirectory}/img/.wallpaper_lock.png";
            }
          ];

          image = [
            {
              monitor = "";
              path = env.hyprlock.pp;
              border_size = 2;
              border_color = colorHelpers.rgba 0.75 colors.on_surface;
              size = 95;
              rounding = -1;
              rotate = 0;
              reload_time = -1;
              reload_cmd = "";
              position = "270, 25";
              halign = "left";
              valign = "center";
            }
          ];

          shape = [
            {
              monitor = "";
              size = "320, 55";
              color = colorHelpers.rgba 0.1 colors.on_surface;
              rounding = -1;
              border_size = 0;
              border_color = colorHelpers.rgba 1 colors.on_surface;
              rotate = 0;
              xray = false;
              position = "160, -140";
              halign = "left";
              valign = "center";
            }
          ];

          label = [
            {
              monitor = "";
              text = "Welcome!";
              color = colorHelpers.rgba 0.75 colors.on_surface;
              font_size = 55;
              font_family = "proportional_font";
              position = "152, 320";
              halign = "left";
              valign = "center";
            }
            {
              monitor = "";
              text = "$TIME";
              color = colorHelpers.rgba 0.75 colors.on_surface;
              font_size = 40;
              font_family = "proportional_font";
              position = "247, 240";
              halign = "left";
              valign = "center";
            }
            {
              monitor = "";
              text = ''cmd[update:60000] date +"%A, %B %d"'';
              color = colorHelpers.rgba 0.75 colors.on_surface;
              font_size = 19;
              font_family = "proportional_font";
              position = "199, 175";
              halign = "left";
              valign = "center";
            }
            {
              monitor = "";
              text = "    $USER";
              color = colorHelpers.rgba 0.8 colors.on_surface;
              font_size = 16;
              font_family = "proportional_font";
              position = "260, -140";
              halign = "left";
              valign = "center";
            }
            {
              monitor = "";
              text = ''cmd[] printf '"First a warning, musical;\nthen the hour, irrevocable.\nThe leaden circles dissolved in the air."\n— Virginia Woolf, Mrs. Dalloway' '';
              color = colorHelpers.rgba 0.65 colors.on_surface;
              text_align = "center";
              font_size = 14;
              font_family = "proportional_font";
              position = "150, 45";
              valign = "bottom";
              halign = "left";
            }
          ];

          input-field = [
            {
              monitor = "";
              size = "320, 55";
              outline_thickness = 2;
              dots_size = 0.2;
              dots_spacing = 0.2;
              dots_center = true;
              outer_color = colorHelpers.rgba 0 colors.outline;
              inner_color = colorHelpers.rgba 0.1 colors.on_surface;
              font_color = colorHelpers.rgba 0.85 colors.on_surface;
              check_color = colorHelpers.rgba 0.8 colors.primary;
              fail_color = colorHelpers.rgba 0.85 colors.error;
              capslock_color = colorHelpers.rgba 0.85 colors.tertiary;
              fade_on_empty = false;
              font_family = "proportional_font";
              placeholder_text = ''<i><span foreground="##${colorHelpers.stripHash colors.on_surface}99">    Enter Password </span></i>'';
              fail_text = ''<i><span foreground="##${colorHelpers.stripHash colors.error}">$FAIL <b>($ATTEMPTS)</b></span></i>'';

              hide_input = false;
              position = "160, -220";
              halign = "left";
              valign = "center";
            }
          ];
        };
      };
    };
  # }}}
}

# -- vim: fdm=marker fdl=0
