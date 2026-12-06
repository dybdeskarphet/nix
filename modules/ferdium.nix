{ ... }:
{
  home.ferdium =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.ferdium ];
    };
}
