{ inputs, ... }:
{
  flake-file.inputs.island.url = "github:dybdeskarphet/island";

  home.island =
    {
      colors,
      colorHelpers,
      ...
    }:
    {
      imports = [ inputs.island.homeModules.default ];

      programs.island = {
        enable = true;
        systemd.enable = true;

        style = ''
          ${colorHelpers.toCssDefineColors colors}

          @define-color island_background @background;
          @define-color island_foreground @on_background;
          @define-color island_muted @on_surface_variant;
          @define-color island_accent @primary;
          @define-color island_urgent @error;
          @define-color island_warning @tertiary;
          @define-color island_surface @surface_container_high;
          @define-color island_surface_hover @surface_container_highest;
          @define-color island_border alpha(@outline_variant, 0.35);

          .pill,
          .tile:not(.slider):not(.list),
          .pill-slider:not(.card-bar),
          .entry,
          .group {
              border: 1px solid @island_border;
          }

          .group .entry {
              border: none;
          }
        '';

        settings = {
          auto-hide = true;
          columns = 6;

          idle = [
            "workspaces"
            "clock"
            "tray"
            "unread"
            "quiet"
          ];

          expanded = [
            "clock"
            "date"
            "niri-mode"
            "microphone"
            "media"
            "volume"
            "brightness"
            "output"
            "notifications"
            "dnd"
            "cpu"
            "gpu"
            "memory"
            "temperature"
            "disk"
            "battery"
            "wifi"
            "bluetooth"
            "tray"
            "title"
          ];

          modules = {
            media.size = [
              6
              1
            ];
            notifications.size = [
              2
              1
            ];
            wifi.size = [
              3
              1
            ];
            bluetooth.size = [
              3
              1
            ];
            tray.size = [
              3
              1
            ];
            title.size = [
              3
              1
            ];

            niri-mode = {
              exec = ''cat "$XDG_RUNTIME_DIR/island-niri-mode" 2>/dev/null || echo normal'';
              states = {
                normal = {
                  icon = "󰕰";
                  title = "Normal";
                  on-click = ''niri msg action load-config-file --path ~/.config/niri/src/modes/immersive.kdl; echo immersive > "$XDG_RUNTIME_DIR/island-niri-mode"'';
                };
                immersive = {
                  icon = "󰊓";
                  title = "Immersive";
                  class = "active";
                  on-click = ''niri msg action load-config-file --path ~/.config/niri/config.kdl; echo normal > "$XDG_RUNTIME_DIR/island-niri-mode"'';
                };
              };
            };

            back.icon = "󰁍";

            notification.rules = [
              {
                match.app = "niri";
                ignore = true;
              }
              {
                match.app = "Screenshot";
                duration-ms = 3000;
              }
              {
                match.desktop-entry = "org.ferdium.Ferdium";
                duration-ms = 8000;
              }
            ];
          };
        };
      };
    };
}
