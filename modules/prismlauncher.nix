{ ... }:
{
  home.prismlauncher =
    {
      pkgs,
      config,
      sandbox,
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

      sandboxedPrism = sandbox.wrap {
        package = prismPkg;
        appId = "org.prismlauncher.PrismLauncher";
        net = true;
        audio = true;
        x11 = true;
        env.SDL_VIDEO_DRIVER = "wayland";
        mkdir = [
          "${config.xdg.dataHome}/PrismLauncher"
          "${config.xdg.configHome}/PrismLauncher"
        ];
        rw = [ config.xdg.userDirs.download ];
      };
    in
    {
      home.packages = [ sandboxedPrism ];
    };
}
