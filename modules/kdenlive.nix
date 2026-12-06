{ ... }:
{
  home.kdenlive =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.kdePackages.kdenlive ];
    };
}
