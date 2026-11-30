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

      sandboxedFerdium = sandbox.wrap (
        { sloth, ... }:
        {
          imports = [ sandbox.comms ];

          app.package = ferdiumPkg;
          flatpak.appId = "org.ferdium.Ferdium";

          bubblewrap = {
            env.TMPDIR = sloth.concat' sloth.runtimeDir "/app/org.ferdium.Ferdium";
            bind.rw = [
              (sloth.mkdir (sloth.concat' sloth.runtimeDir "/app/org.ferdium.Ferdium"))
              (sloth.mkdir "${config.xdg.configHome}/Ferdium")
              config.xdg.userDirs.download
              config.xdg.userDirs.pictures
            ];
          };
        }
      );
    in
    {
      home.packages = [ sandboxedFerdium ];
    };
}
