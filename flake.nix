# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  description = "Dybdeskarphet NixOS";

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  inputs = {
    caveman = {
      url = "github:JuliusBrussee/caveman";
      flake = false;
    };
    context-mode = {
      url = "github:mksglu/context-mode";
      flake = false;
    };
    elephant-community = {
      url = "github:abenz1267/elephant-community";
      flake = false;
    };
    flake-file.url = "github:vic/flake-file";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    goose.url = "github:dybdeskarphet/goose/feat/config-acp-agents";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree.url = "github:vic/import-tree";
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neovim-config = {
      url = "github:dybdeskarphet/neovim-config";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-small.url = "github:NixOS/nixpkgs/nixos-unstable-small";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";
    photogimp = {
      url = "github:Diolinux/PhotoGIMP";
      flake = false;
    };
    private = {
      url = "git+ssh://git@github.com/dybdeskarphet/nix-private";
      flake = false;
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    yazi-djvu = {
      url = "github:Shallow-Seek/djvu-view.yazi";
      flake = false;
    };
    yazi-plugins = {
      url = "github:dybdeskarphet/yazi-plugins";
      flake = false;
    };
  };
}
