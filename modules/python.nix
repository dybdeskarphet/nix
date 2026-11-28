{ ... }:
{
  home.python =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        python3
        uv
      ];

      xdg.configFile."matplotlib/matplotlibrc".text = ''
        backend: qtagg
      '';

      home.sessionVariables = {
        QT_API = "PyQt6";
      };
    };
}
