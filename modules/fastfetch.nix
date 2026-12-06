{ ... }:
{
  home.fastfetch =
    { colors, lib, ... }:
    let
      seeleLogo = ''
          $1,--------------v--------------,
           \             |             /
          $2_.-;==;-._     $1|     $2_.-;==;/._
        <`  $3(    )  $2`>   $1|   $2<`  $3(    )  $2`>
          `^-*v=*-^`     $1|     $2`^-*=v*-^`
          $2_.-;=\;-._     $1|     $2_.-;/=;-._
        <`  $3(    )  $2`>   $1|   $2<`  $3(    )  $2`>
          `^-*==*\^`     $1|     $2`^r*==*-^`
          $2_.-;==;-\_     $1|     $2_/-;==;-._
        <`  $3(    )  $2`>   $1|   $2<`  $3(    )  $2`>
          `^-*==*-^`$1\    |    /$2`^-*==*-^`
                     $1\   |   / $2_.-;==;-._
                      $1\  |  /$2<`  $3(    )  $2`>
                       $1\ | /   $2`^-*==*-^`
                        $1\|/
                         `'';

      paletteDots =
        lib.concatMapStringsSep " " (c: "{#${c}}●") [
          colors.source_color
          colors.primary
          colors.secondary
          colors.tertiary
          colors.tertiary_fixed
          colors.on_surface
          colors.outline
        ]
        + "{#}";
    in
    {
      programs.fastfetch = {
        enable = true;

        settings = {
          logo = {
            type = "data";
            source = seeleLogo;
            color = {
              "1" = colors.outline;
              "2" = colors.primary;
              "3" = colors.tertiary_fixed;
            };
            padding = {
              top = 1;
              left = 1;
              right = 3;
            };
          };

          display = {
            separator = "  ";
            color = {
              keys = colors.primary;
              title = colors.tertiary_fixed;
              output = colors.on_surface;
              separator = colors.outline;
            };
          };

          modules = [
            "title"
            {
              type = "separator";
              string = "─";
            }
            {
              type = "os";
              key = " os     ";
            }
            {
              type = "kernel";
              key = " kernel ";
            }
            {
              type = "wm";
              key = " wm     ";
            }
            {
              type = "terminal";
              key = " term   ";
            }
            {
              type = "shell";
              key = " shell  ";
            }
            {
              type = "packages";
              key = "󰏖 pkgs   ";
            }
            {
              type = "memory";
              key = " mem    ";
            }
            {
              type = "uptime";
              key = "󰅐 uptime ";
            }
            "break"
            {
              type = "custom";
              format = paletteDots;
            }
          ];
        };
      };
    };
}
