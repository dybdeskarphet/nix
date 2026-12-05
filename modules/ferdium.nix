{ ... }:
{
  home.ferdium =
    {
      pkgs,
      config,
      sandbox,
      ...
    }:
    let
      ferdiumPkg = pkgs.symlinkJoin {
        name = "ferdium-${pkgs.ferdium.version}";
        paths = [ pkgs.ferdium ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        meta = pkgs.ferdium.meta // {
          mainProgram = "ferdium";
        };
        postBuild = ''
          rm $out/bin/ferdium
          makeWrapper ${pkgs.ferdium}/bin/ferdium $out/bin/ferdium \
            --add-flags "--no-sandbox"
        '';
      };

      sandboxedFerdium = sandbox.wrap {
        package = ferdiumPkg;
        appId = "org.ferdium.Ferdium";
        net = true;
        audio = true;
        x11 = true;
        notify = true;
        tray = true;
        mkdir = [ "${config.xdg.configHome}/Ferdium" ];
        rw = [
          config.xdg.userDirs.download
          config.xdg.userDirs.pictures
        ];
        extra =
          { sloth, ... }:
          {
            bubblewrap = {
              env.TMPDIR = sloth.concat' sloth.runtimeDir "/app/org.ferdium.Ferdium";
              bind.rw = [
                (sloth.mkdir (sloth.concat' sloth.runtimeDir "/app/org.ferdium.Ferdium"))
              ];
            };
          };
      };
    in
    {
      home.packages = [ sandboxedFerdium ];
    };
}
