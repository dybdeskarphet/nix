{ inputs, ... }:
{
  flake-file.inputs.neovim-config = {
    url = "github:dybdeskarphet/neovim-config";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  nixos.neovim =
    { pkgs, ... }:
    {
      programs.neovim = {
        enable = true;
        package = inputs.neovim-config.packages.${pkgs.stdenv.hostPlatform.system}.default;
        vimAlias = true;
        viAlias = true;
      };
    };

  home.neovim =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        unzip
        nodejs
        python3
        dotnet-sdk_10
      ];
    };
}
