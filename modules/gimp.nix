{ ... }:
{
  home.gimp =
    {
      pkgs,
      lib,
      inputs,
      config,
      sandbox,
      ...
    }:
    let
      sandboxedGimp = sandbox.wrap (
        { sloth, ... }:
        {
          imports = [ sandbox.offline ];

          app = {
            package = pkgs.gimp;
            extraEntrypoints = [
              "/bin/gimp-3.2"
              "/bin/gimp-3"
            ];
          };
          flatpak.appId = "org.gimp.GIMP";

          bubblewrap.bind.rw = [
            (sloth.mkdir "${config.xdg.configHome}/GIMP")
            config.xdg.userDirs.pictures
            config.xdg.userDirs.download
          ];
        }
      );
    in
    {
      home.packages = [
        sandboxedGimp
      ];

      home.activation.setupPhotoGIMP = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        GIMP_DIR="${config.xdg.configHome}/GIMP/3.2"
        if [ ! -d "$GIMP_DIR" ]; then
          $DRY_RUN_CMD mkdir -p "$GIMP_DIR"
          $DRY_RUN_CMD cp -rn ${inputs.photogimp}/.config/GIMP/3.0/* "$GIMP_DIR/"
          $DRY_RUN_CMD chmod -R u+w "$GIMP_DIR"
        fi
      '';

      xdg.desktopEntries.photogimp = {
        name = "PhotoGIMP";
        genericName = "Image Editor (Photoshop Layout)";
        comment = "GIMP with Photoshop UI and shortcuts";
        exec = "gimp %U";
        icon = "${inputs.photogimp}/.local/share/icons/hicolor/256x256/256x256.png";
        terminal = false;
        categories = [
          "Graphics"
          "2DGraphics"
          "RasterGraphics"
        ];
        mimeType = [
          "image/bmp"
          "image/gimp"
          "image/jpeg"
          "image/png"
          "image/tiff"
        ];
      };

      programs.yazi.settings = lib.mkIf config.programs.yazi.enable {
        opener.open_gimp = [
          {
            run = "gimp %s";
            desc = "Open with GIMP";
            orphan = true;
          }
        ];

        open.prepend_rules = lib.mkBefore [
          {
            mime = "image/{xcf,adobe.photoshop}";
            use = "open_gimp";
          }
        ];
      };
    };
}
