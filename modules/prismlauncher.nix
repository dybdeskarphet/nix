{ ... }:
{
  home.prismlauncher =
    {
      pkgs,
      config,
      ...
    }:
    let
      prismPkg = pkgs.prismlauncher.override {
        jdks = with pkgs; [
          temurin-bin-25
          temurin-bin-21
          temurin-bin-17
          temurin-bin-8
        ];
      };
    in
    {
      home.packages = [
        (config.lib.sandbox.wrap (
          { sloth, ... }:
          {
            app.package = prismPkg;
            flatpak.appId = "org.prismlauncher.PrismLauncher";
            bubblewrap = {
              network = true;
              sockets = {
                pulse = true;
                pipewire = true;
                x11 = true;
              };
              env.SDL_VIDEO_DRIVER = "wayland";
              bind.rw = [
                (sloth.mkdir "${config.xdg.dataHome}/PrismLauncher")
                (sloth.mkdir "${config.xdg.configHome}/PrismLauncher")
                config.xdg.userDirs.download
              ];
            };
          }
        ))
      ];
    };
}
