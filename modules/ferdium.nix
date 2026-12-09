{ ... }:
{
  home.ferdium =
    {
      pkgs,
      config,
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
    in
    {
      home.packages = [
        (config.sandbox.wrap (
          { sloth, ... }:
          {
            app.package = ferdiumPkg;
            flatpak.appId = "org.ferdium.Ferdium";
            dbus.policies = {
              "org.freedesktop.Notifications" = "talk";
              "org.kde.StatusNotifierWatcher" = "talk";
              "org.freedesktop.StatusNotifierWatcher" = "talk";
              # Workaround for Electron 43 StatusIconLinuxDbus in bwrap (--unshare-pid -> PID 2);
              # fixed upstream in electron/electron#53641.
              "org.freedesktop.StatusNotifierItem-2-1" = "own";
              "org.freedesktop.StatusNotifierItem-2-2" = "own";
            };
            bubblewrap = {
              network = true;
              sockets = {
                pulse = true;
                pipewire = true;
                x11 = true;
              };
              env.TMPDIR = sloth.concat' sloth.runtimeDir "/app/org.ferdium.Ferdium";
              bind.rw = [
                (sloth.mkdir "${config.xdg.configHome}/Ferdium")
                (sloth.mkdir (sloth.concat' sloth.runtimeDir "/app/org.ferdium.Ferdium"))
                config.xdg.userDirs.download
                config.xdg.userDirs.pictures
              ];
            };
          }
        ))
      ];
    };
}
