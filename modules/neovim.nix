{ inputs, ... }:
{
  flake-file.inputs.neovim-config = {
    url = "github:dybdeskarphet/neovim-config";
    flake = false;
  };

  nixos.neovim =
    { config, ... }:
    {
      assertions = [
        {
          assertion = config.programs.nix-ld.enable;
          message = "neovim needs programs.nix-ld.enable to be enabled";
        }
      ];

      programs.neovim = {
        enable = true;
        vimAlias = true;
        viAlias = true;
      };
    };

  home.neovim =
    { pkgs, lib, ... }:
    {
      xdg.configFile."nvim" = {
        source = lib.cleanSourceWith {
          src = inputs.neovim-config;
          filter = path: _type: baseNameOf path != "nvim-pack-lock.json";
        };
        recursive = true;
      };

      home.packages = with pkgs; [
        # general
        unzip
        ripgrep
        fd

        # treesitter & mason
        gcc
        gnumake
        nodejs
        python3
        dotnet-sdk_10
        tree-sitter

        # nix lsp
        nixd
        nixfmt

        # markdown
        pandoc
        typst
      ];
    };
}
