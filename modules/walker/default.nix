{ ... }:
{
  flake-file.inputs.elephant-community = {
    url = "github:abenz1267/elephant-community";
    flake = false;
  };

  home.walker =
    {
      pkgs,
      inputs,
      colors,
      colorHelpers,
      ...
    }:
    {
      home.packages = [ pkgs.netcat-openbsd ];

      services.elephant = {
        enable = true;
        settings = {
          ignored_providers = [
            "1password"
            "aptpackages"
            "archlinuxpkgs"
            "bitwarden"
            "bookmarks"
            "dnfpackages"
            "files"
            "niriactions"
            "nirisessions"
            "playerctl"
            "protonpass"
            "snippets"
            "todo"
            "unicode"
            "websearch"
            "windows"
            "wireplumber"
          ];
        };
      };

      xdg.configFile = {
        "elephant/providerlist.toml".source = (pkgs.formats.toml { }).generate "providerlist.toml" {
          hidden = [
            "desktopapplications"
            "runner"
          ];
        };
        "elephant/menus/bookmarks.lua".source = "${inputs.elephant-community}/bookmarks/bookmarks.lua";
        "elephant/menus/nerdfont-icons.lua".source =
          "${inputs.elephant-community}/nerdfont-icons/nerdfont-icons.lua";
      };

      services.walker = {
        enable = true;
        systemd.enable = true;
        enableElephantIntegration = true;

        # Settings {{{
        settings = {
          force_keyboard_focus = true;
          click_to_close = false;
          close_when_open = true;
          selection_wrap = true;
          hide_action_hints = true;
          hide_quick_activation = true;
          ext_background_effect_blur = true;
          blur_corner_radius = 8;

          shell = {
            layer = "overlay";
            anchor_top = false;
            anchor_bottom = false;
            anchor_left = false;
            anchor_right = false;
          };

          providers = {
            default = [
              "providerlist"
              "desktopapplications"
              "runner"
              "menus:niri"
              "menus:quickmenu"
              "menus:scrcpy"
              "menus:tablet"
            ];
            empty = [
              "providerlist"
              "desktopapplications"
            ];
            ignore_preview = [
              "providerlist"
              "desktopapplications"
              "runner"
              "menus"
            ];
          };

          placeholders = {
            default = {
              input = "Open...";
              list = "No results";
            };
            bluetooth = {
              input = "Bluetooth...";
              list = "No devices";
            };
            calc = {
              input = "Calculate...";
              list = "No results";
            };
            clipboard = {
              input = "Clipboard...";
              list = "Empty clipboard";
            };
            symbols = {
              input = "Emojis...";
              list = "No symbols";
            };
            providerlist = {
              input = "Providers...";
              list = "No providers";
            };
            runner = {
              input = "Run...";
              list = "No commands";
            };
            desktopapplications = {
              input = "Applications...";
              list = "No applications";
            };
            "menus:bookmarks" = {
              input = "Bookmarks...";
              list = "No bookmarks";
            };
            "menus:nerdfont" = {
              input = "Nerd Font Icons...";
              list = "No icons";
            };
          };
        };
        # }}}

        # Theme & Styling {{{
        theme = {
          name = "custom";
          layout.layout = ./layout.xml;

          style = ''
            * {
              all: unset;
            }

            window,
            .window {
              background: transparent;
              font-family: "proportional_font";
              font-size: 13pt;
              font-weight: 500;
              color: ${colors.on_surface};
            }

            scrollbar {
              opacity: 0;
            }

            .normal-icons {
              -gtk-icon-size: 16px;
            }

            .large-icons {
              -gtk-icon-size: 24px;
            }

            .box-wrapper {
              background-color: ${colorHelpers.rgba 0.8 colors.surface_container_low};
              border: 1px solid ${colorHelpers.rgba 0.7 colors.outline_variant};
              border-radius: 8px;
            }

            .search-container {
              padding: 15px 18px;
              border-bottom: 1px solid ${colorHelpers.rgba 0.4 colors.outline_variant};
            }

            .input {
              caret-color: ${colors.primary};
            }

            .input placeholder {
              color: ${colors.on_surface_variant};
            }

            .input selection {
              background-color: ${colorHelpers.rgba 0.25 colors.primary};
            }

            .placeholder,
            .elephant-hint {
              padding: 12px 18px;
              color: ${colors.on_surface_variant};
            }

            .scroll {
              padding: 8px;
            }

            .item-box {
              padding: 10px 12px;
              margin: 1px 0;
              border: 1px solid transparent;
              border-radius: 5px;
            }

            child:selected .item-box {
              background-color: ${colorHelpers.rgba 0.1 colors.on_surface};
              border: 1px solid ${colorHelpers.rgba 0.6 colors.outline_variant};
              color: ${colors.primary};
            }

            .item-subtext {
              font-size: 10pt;
              color: ${colors.on_surface_variant};
            }

            .item-image-text {
              font-size: 15pt;
            }

            .preview {
              padding: 12px;
              border-left: 1px solid ${colorHelpers.rgba 0.4 colors.outline_variant};
              color: ${colors.on_surface};
            }

            .preview .large-icons {
              -gtk-icon-size: 64px;
            }

            .bluetooth.disconnected {
              opacity: 0.5;
            }

            .calc .item-text {
              font-size: 18pt;
            }

            .symbols .item-image {
              font-size: 20pt;
            }

            .error {
              padding: 9px 18px;
              background-color: ${colorHelpers.rgba 0.5 colors.error_container};
              color: ${colors.on_error_container};
            }
          '';
        };
        # }}}
      };
    };
}

# -- vim: fdm=marker fdl=0
