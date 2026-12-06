{ ... }:
{
  home.zotero =
    {
      pkgs,
      pkgs-stable,
      lib,
      config,
      ...
    }:
    {
      home.packages = [
        (config.lib.sandbox.wrap (
          { sloth, ... }:
          {
            app.package = pkgs-stable.zotero;
            flatpak.appId = "org.zotero.Zotero";
            bubblewrap = {
              network = true;
              sockets.x11 = true;
              env.PATH = lib.makeBinPath [ pkgs.coreutils ];
              bind.ro = [
                "/sys/bus/pci"
                "/sys/devices"
              ];
              bind.rw = [
                (sloth.mkdir "${config.home.homeDirectory}/Zotero")
                (sloth.mkdir "${config.home.homeDirectory}/.zotero")
                config.xdg.userDirs.documents
                config.xdg.userDirs.download
              ];
            };
          }
        ))
      ];
    };
}
