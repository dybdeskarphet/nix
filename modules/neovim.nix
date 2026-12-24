{ inputs, ... }:
{
  flake-file.inputs.neovim-config = {
    url = "github:dybdeskarphet/neovim-config";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  nixos.neovim =
    { pkgs, ... }:
    let
      nvim = inputs.neovim-config.packages.${pkgs.stdenv.hostPlatform.system}.default;
      nvimWithAliases = pkgs.symlinkJoin {
        name = "neovim-${nvim.version or "wrapped"}";
        paths = [ nvim ];
        postBuild = ''
          ln -s "$out/bin/nvim" "$out/bin/vi"
          ln -s "$out/bin/nvim" "$out/bin/vim"
        '';
      };
    in
    {
      environment.systemPackages = [ nvimWithAliases ];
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
