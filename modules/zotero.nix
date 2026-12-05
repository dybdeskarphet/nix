{ ... }:
{
  home.zotero =
    {
      pkgs,
      pkgs-stable,
      lib,
      config,
      sandbox,
      ...
    }:
    let
      sandboxedZotero = sandbox.wrap {
        package = pkgs-stable.zotero;
        appId = "org.zotero.Zotero";
        net = true;
        x11 = true;
        env.PATH = lib.makeBinPath [ pkgs.coreutils ];
        ro = [
          "/sys/bus/pci"
          "/sys/devices"
        ];
        mkdir = [
          "${config.home.homeDirectory}/Zotero"
          "${config.home.homeDirectory}/.zotero"
        ];
        rw = [
          config.xdg.userDirs.documents
          config.xdg.userDirs.download
        ];
      };
    in
    {
      home.packages = [ sandboxedZotero ];
    };
}
