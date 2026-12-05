{ ... }:
{
  flake-file.inputs = {
    yazi-plugins = {
      url = "github:dybdeskarphet/yazi-plugins";
      flake = false;
    };
    yazi-djvu = {
      url = "github:Shallow-Seek/djvu-view.yazi";
      flake = false;
    };
  };

  home.yazi =
    {
      pkgs,
      lib,
      inputs,
      config,
      colors,
      ...
    }:
    {
      programs.yazi = {
        enable = true;

        package = pkgs.yazi.override {
          _7zz = pkgs._7zz-rar;
        };
        enableFishIntegration = true;
        shellWrapperName = "r";

        initLua = ''
          local colors = { primary = "${colors.primary}" }

          ${builtins.readFile ./init.lua}
        '';

        keymap = import ./_keymap.nix { };
        settings = import ./_settings.nix { inherit lib config; };
        theme = import ./_theme.nix { inherit colors; };

        plugins = {
          rnote = "${inputs.yazi-plugins}/rnote.yazi";
          svgz = "${inputs.yazi-plugins}/svgz.yazi";
          toggle-ratio = "${inputs.yazi-plugins}/toggle-ratio.yazi";
          smart-enter = pkgs.yaziPlugins.smart-enter;
          recycle-bin = pkgs.yaziPlugins.recycle-bin;
          toggle-pane = pkgs.yaziPlugins.toggle-pane;
          piper = pkgs.yaziPlugins.piper;
          office = pkgs.yaziPlugins.office;
          vcs-files = pkgs.yaziPlugins.vcs-files;
          git = {
            package = pkgs.yaziPlugins.git;
            setup = true;
          };
          djvu = inputs.yazi-djvu;
        };

        extraPackages = with pkgs; [
          dragon-drop
          qrcp
          ouch
          zip
          fzf
          ripgrep
          bat
          rich-cli
        ];
      };
    };
}
