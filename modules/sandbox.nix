{ inputs, ... }:
{
  flake-file.inputs.nixpak = {
    url = "github:nixpak/nixpak";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  home.sandbox =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    let
      mk = inputs.nixpak.lib.nixpak {
        inherit lib pkgs;
      };

      xdgDataDirs = lib.makeSearchPath "share" (
        lib.unique (
          lib.filter (p: p != null) [
            (config.gtk.theme.package or null)
            (config.gtk.iconTheme.package or null)
            (config.gtk.cursorTheme.package or null)
          ]
          ++ [
            pkgs.adwaita-icon-theme
            pkgs.hicolor-icon-theme
            pkgs.shared-mime-info
          ]
        )
      );

      mkSandbox =
        {
          package,
          appId,
          binPath ? null,
          extraEntrypoints ? [ ],
          net ? false,
          audio ? false,
          x11 ? false,
          mpris ? false,
          notify ? false,
          tray ? false,
          isolatedConfig ? false,
          dbus ? true,
          dbusPolicies ? { },
          env ? { },
          ro ? [ ],
          rw ? [ ],
          mkdir ? [ ],
          extra ? [ ],
        }:
        mk {
          config =
            { sloth, ... }:
            {
              imports =
                [ inputs.nixpak.nixpakModules.gui-base ]
                ++ lib.optional net inputs.nixpak.nixpakModules.network
                ++ lib.optional mpris inputs.nixpak.nixpakModules.mpris2-player
                ++ lib.toList extra;

              app = {
                inherit package;
              }
              // lib.optionalAttrs (binPath != null) { inherit binPath; }
              // lib.optionalAttrs (extraEntrypoints != [ ]) { inherit extraEntrypoints; };

              flatpak.appId = appId;
              gpu.provider = lib.mkForce "nixos";
              timeZone.enable = true;

              fonts.fonts =
                osConfig.fonts.packages
                ++ lib.optional ((config.gtk.font.package or null) != null) config.gtk.font.package;

              dbus = {
                enable = lib.mkIf (!dbus) false;
                policies =
                  lib.optionalAttrs notify { "org.freedesktop.Notifications" = "talk"; }
                  // lib.optionalAttrs tray {
                    "org.kde.StatusNotifierWatcher" = "talk";
                    "org.freedesktop.StatusNotifierWatcher" = "talk";
                  }
                  // dbusPolicies;
              };

              bubblewrap = {
                dieWithParent = true;
                newSession = true;
                sockets = {
                  pulse = lib.mkForce audio;
                  pipewire = audio;
                  inherit x11;
                };
                env = {
                  XDG_DATA_DIRS = lib.mkForce xdgDataDirs;
                }
                // env;
                bind = {
                  ro = [
                    "/etc/passwd"
                    "/etc/group"
                  ]
                  ++ ro;
                  rw = [
                    [
                      (sloth.mkdir (sloth.concat' sloth.appCacheDir "/tmp"))
                      "/tmp"
                    ]
                    [
                      (sloth.mkdir sloth.appCacheDir)
                      sloth.xdgCacheHome
                    ]
                  ]
                  ++ lib.optional isolatedConfig [
                    (sloth.mkdir sloth.appConfigDir)
                    sloth.xdgConfigHome
                  ]
                  ++ map sloth.mkdir mkdir
                  ++ rw;
                };
              };
            };
        };
    in
    {
      _module.args.sandbox = {
        mk = mkSandbox;
        wrap = args: (mkSandbox args).config.env;
      };
    };
}
