{ ... }:
{
  home.zotero =
    { pkgs-stable, ... }:
    {
      home.packages = [ pkgs-stable.zotero ];
    };
}
