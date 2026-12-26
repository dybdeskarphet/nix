{ inputs, ... }:
{
  flake-file.inputs.neovim-config = {
    url = "github:dybdeskarphet/neovim-config";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  home.neovim =
    { pkgs, ... }:
    {
      imports = [ inputs.neovim-config.homeManagerModules.default ];

      programs.neovim = {
        enable = true;
        viAlias = true;
        vimAlias = true;
      };

      programs.fish.shellAliases = {
        "svim" = "sudo nvim";
        "nev" = "nvim ~/code/nix-private/env.nix";
      };

      home.packages = with pkgs; [
        unzip
        nodejs
        python3
        dotnet-sdk_10
      ];
    };
}
