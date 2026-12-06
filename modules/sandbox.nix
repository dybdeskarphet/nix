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
      mkNixPak = inputs.nixpak.lib.nixpak { inherit lib pkgs; };

      themePkgs = lib.unique (
        lib.remove null [
          (config.gtk.theme.package or null)
          (config.gtk.iconTheme.package or null)
          (config.gtk.cursorTheme.package or null)
          pkgs.adwaita-icon-theme
          pkgs.hicolor-icon-theme
          pkgs.shared-mime-info
        ]
      );

      base =
        { config, sloth, ... }:
        {
          gpu.enable = lib.mkDefault true;
          locale.enable = true;
          timeZone.enable = true;
          etc.sslCertificates.enable = lib.mkDefault config.bubblewrap.network;

          fonts = {
            enable = lib.mkDefault true;
            fonts = osConfig.fonts.packages;
          };

          dbus.policies = {
            "${config.flatpak.appId}" = "own";
            "${config.flatpak.appId}.*" = "own";
            "org.freedesktop.DBus" = "talk";
            "org.freedesktop.portal.*" = "talk";
            "ca.desrt.dconf" = "talk";
            "org.gtk.vfs" = "talk";
            "org.gtk.vfs.*" = "talk";
            "org.a11y.Bus" = "talk";
          };

          bubblewrap = {
            dieWithParent = true;
            newSession = true;
            network = lib.mkDefault false;
            sockets.wayland = lib.mkDefault true;

            env = {
              XDG_DATA_DIRS = lib.mkDefault (lib.makeSearchPath "share" themePkgs);
              XCURSOR_PATH = lib.mkDefault (lib.makeSearchPath "share/icons" themePkgs);
            };

            bind = {
              rw = [
                [
                  (sloth.mkdir (sloth.concat' sloth.appCacheDir "/tmp"))
                  "/tmp"
                ]
                [
                  (sloth.mkdir sloth.appCacheDir)
                  sloth.xdgCacheHome
                ]
                (sloth.concat' sloth.xdgCacheHome "/mesa_shader_cache")
                (sloth.concat' sloth.xdgCacheHome "/mesa_shader_cache_db")
                (sloth.concat' sloth.xdgCacheHome "/radv_builtin_shaders")

                (sloth.concat' sloth.runtimeDir "/at-spi/bus")
                (sloth.concat' sloth.runtimeDir "/gvfsd")
                (sloth.concat' sloth.runtimeDir "/dconf")
                [
                  (sloth.concat' sloth.runtimeDir "/doc/by-app/${config.flatpak.appId}")
                  (sloth.concat' sloth.runtimeDir "/doc")
                ]
              ];

              ro = [
                "/etc/passwd"
                "/etc/group"
                (sloth.concat' sloth.xdgConfigHome "/gtk-2.0")
                (sloth.concat' sloth.xdgConfigHome "/gtk-3.0")
                (sloth.concat' sloth.xdgConfigHome "/gtk-4.0")
                (sloth.concat' sloth.xdgConfigHome "/dconf")
              ];
            };
          };
        };
    in
    {
      options.sandbox.wrap = lib.mkOption {
        type = lib.types.functionTo lib.types.package;
        default =
          mod:
          (mkNixPak {
            config.imports = [
              base
              mod
            ];
          }).config.env;
        readOnly = true;
      };
    };
}
