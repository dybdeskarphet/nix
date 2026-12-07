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
      env,
      ...
    }:
    let
      sortRules = env.yazi.sortRules or { };

      # Lua Sections {{{
      folderRules = ''
        local default_sort = { by = "natural", reverse = false, dir_first = true }
        local sort_rules = ${lib.generators.toLua { } sortRules}

        ps.sub("ind-sort", function(opt)
          local rule = sort_rules[cx.active.current.cwd.name] or default_sort
          opt.by, opt.reverse, opt.dir_first = rule.by, rule.reverse, rule.dir_first
          return opt
        end)
      '';

      ownerStatus = ''
        Status:children_add(function()
          local h = cx.active.current.hovered
          if h == nil or ya.target_family() ~= "unix" then
            return ""
          end

          return ui.Line({
            ui.Span(ya.user_name(h.cha.uid) or tostring(h.cha.uid)):fg("${colors.primary}"),
            ":",
            ui.Span(ya.group_name(h.cha.gid) or tostring(h.cha.gid)):fg("${colors.primary}"),
            " ",
          })
        end, 500, Status.RIGHT)
      '';

      symlinkStatus = ''
        Status:children_add(function(self)
          local h = self._current.hovered
          if h and h.link_to then
            return "  " .. tostring(h.link_to)
          else
            return ""
          end
        end, 3300, Status.LEFT)
      '';
      # }}}
    in
    {
      programs.yazi = {
        enable = true;

        package = pkgs.yazi.override {
          _7zz = pkgs._7zz-rar;
        };
        enableFishIntegration = true;
        shellWrapperName = "r";

        initLua = lib.mkMerge [
          (lib.mkIf (sortRules != { }) folderRules)
          ownerStatus
          symlinkStatus
        ];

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
