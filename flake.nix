{
  description = "Dybdeskarphet NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";
    nixpkgs-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    import-tree.url = "github:vic/import-tree";
    elephant-community = {
      url = "github:abenz1267/elephant-community";
      flake = false;
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neovim-config = {
      url = "github:dybdeskarphet/neovim-config";
      flake = false;
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    private = {
      url = "git+ssh://git@github.com/dybdeskarphet/nix-private";
      flake = false;
    };
    photogimp = {
      url = "github:Diolinux/PhotoGIMP";
      flake = false;
    };
    yazi-plugins = {
      url = "github:dybdeskarphet/yazi-plugins";
      flake = false;
    };
    yazi-djvu = {
      url = "github:Shallow-Seek/djvu-view.yazi";
      flake = false;
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.modules
        (inputs.nixpkgs.lib.mkAliasOptionModule [ "nixos" ] [ "flake" "modules" "nixos" ])
        (inputs.nixpkgs.lib.mkAliasOptionModule [ "home" ] [ "flake" "modules" "homeManager" ])
        (inputs.import-tree ./modules)
      ];
      systems = [ "x86_64-linux" ];
    };
}
