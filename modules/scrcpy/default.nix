{ ... }:
{
  home.scrcpy =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    let
      scrcpyPkg = pkgs.symlinkJoin {
        name = "scrcpy";
        paths = [ pkgs.scrcpy ];
        buildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/scrcpy \
            --add-flags "--no-audio"
        '';
      };

      hasTabletCamDeps =
        osConfig.services.avahi.enable && builtins.elem "v4l2loopback" osConfig.boot.kernelModules;

      tabletCam = pkgs.writeShellApplication {
        name = "tablet-cam";
        runtimeInputs = [
          scrcpyPkg
          pkgs.android-tools
          pkgs.avahi
          pkgs.libnotify
          pkgs.gawk
          pkgs.procps
          pkgs.gnugrep
          pkgs.coreutils
          pkgs.util-linux
        ];
        text = builtins.readFile ./tablet-cam.sh;
      };
    in
    {
      warnings = lib.optional (
        !hasTabletCamDeps
      ) "scrcpy: services.avahi & v4l2loopback is disabled, skipping integration";

      home.packages = [
        scrcpyPkg
        pkgs.android-tools
      ]
      ++ lib.optional hasTabletCamDeps tabletCam;

      xdg.configFile."elephant/menus/scrcpy.toml" = lib.mkIf hasTabletCamDeps {
        source = (pkgs.formats.toml { }).generate "scrcpy.toml" {
          name = "scrcpy";
          name_pretty = "Scrcpy";
          icon = "󰄀";
          fixed_order = true;
          entries = [
            {
              text = "tablet: toggle camera";
              icon = "󰄀";
              actions.activate = "tablet-cam toggle";
            }
          ];
        };
      };

      programs.yazi.settings = lib.mkIf config.programs.yazi.enable {
        opener.install_apk = [
          {
            run = "adb install %s";
            desc = "Install the APK File";
            block = false;
          }
        ];

        open.prepend_rules = [
          {
            mime = "application/android.package-archive";
            use = [
              "extract"
              "install_apk"
            ];
          }
        ];
      };
    };
}
