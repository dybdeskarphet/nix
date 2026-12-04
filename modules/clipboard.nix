{ ... }:
{
  home.clipboard =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        wl-clipboard
      ];

      programs.fish.shellAbbrs = {
        toclipboard = "wl-copy";
      };
    };
}
