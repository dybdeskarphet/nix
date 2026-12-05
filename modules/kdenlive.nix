{ ... }:
{
  home.kdenlive =
    {
      pkgs,
      config,
      sandbox,
      ...
    }:
    let
      sandboxedKdenlive = sandbox.wrap {
        package = pkgs.kdePackages.kdenlive;
        appId = "org.kde.kdenlive";
        audio = true;
        mpris = true;
        isolatedConfig = true;
        mkdir = [ "${config.xdg.dataHome}/kdenlive" ];
        rw = [
          config.xdg.userDirs.videos
          config.xdg.userDirs.music
          config.xdg.userDirs.pictures
          config.xdg.userDirs.download
        ];
      };
    in
    {
      home.packages = [ sandboxedKdenlive ];
    };
}
