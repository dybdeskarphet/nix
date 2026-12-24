{ inputs, ... }:
{
  flake-file.inputs.neovim-config = {
    url = "github:dybdeskarphet/neovim-config";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  nixos.neovim =
    { config, ... }:
    {
      imports = [ inputs.neovim-config.nixosModules.default ];

      programs.neovim-config = {
        enable = true;
        viAlias = true;
        vimAlias = true;
        defaultEditor = false;
        browser = "brave --new-window";
        pdfViewer = "zathura";
        latexCompiler = "latexrun";
        pythonRepl.enable = true;
        ai = {
          agy.enable = true;
          claudeCode.enable = true;
          copilot.enable = true;
        };
        nixd = {
          flake = "(builtins.getFlake (toString ./.))";
          system = null;
          hostname = config.networking.hostName;
          homeManager.enable = true;
        };
        locale = {
          spelllang = "tr";
          pandocLang = "tr-TR";
          paperSize = "a4";
          mainFont = "Libertinus Serif";
        };
        nerdFont.enable = true;
      };
    };

  home.neovim =
    { pkgs, ... }:
    {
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
