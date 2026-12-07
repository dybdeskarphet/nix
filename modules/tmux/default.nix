{ ... }:
{
  home.tmux =
    {
      lib,
      config,
      colors,
      env,
      ...
    }:
    let
      tmuxpSessions = env.tmuxp.sessions or { };
      tmuxpAbbrs = env.tmuxp.abbrs or { };

      # Extra Config Sections {{{
      bindings = ''
        bind | split-window -h
        bind - split-window -v
        unbind '"'
        unbind %

        bind -n M-Left select-pane -L
        bind -n M-Right select-pane -R
        bind -n M-Up select-pane -U
        bind -n M-Down select-pane -D

        bind -n M-c new-window -c "#{pane_current_path}"
        bind -n M-m next-window
        bind -n M-n previous-window
        ${lib.concatMapStringsSep "\n" (n: "bind -n M-${toString n} select-window -t ${toString n}") (
          lib.range 1 9
        )}
        # bind -n M-q confirm-before -p "kill-window #W? (y/n)" kill-window
      '';

      keyboard = ''
        set -g xterm-keys on
        set -g extended-keys on
        bind -n 'ʩ' send-keys 'İ'
      '';

      bells = ''
        set -g visual-activity off
        set -g visual-bell off
        set -g visual-silence off
        setw -g monitor-activity off
        set -g bell-action none
      '';

      theme = ''
        set -g clock-mode-colour "${colors.primary}"
        set -g mode-style 'fg=${colors.on_secondary},bg=${colors.secondary},bold'

        set -g pane-border-style 'fg=${colors.outline_variant}'
        set -g pane-active-border-style 'fg=${colors.primary}'

        set -g message-style 'fg=${colors.on_error_container},bg=${colors.error_container},bold'
        set -g window-status-bell-style '''
      '';

      statusbar = ''
        set -g status-interval 60
        set -g status-position bottom
        set -g status-justify left
        set -g status-style '''

        set -g status-left-length 40
        set -g status-left "#[fg=${colors.primary_container},bg=default]#[fg=${colors.on_primary_container},bg=${colors.primary_container}] #S#[fg=${colors.primary_container},bg=default] "

        set -g status-right-length 60
        set -g status-right "#[fg=${colors.primary_container},bg=default,bold]#[fg=${colors.on_primary_container},bg=${colors.primary_container},bold]%Y-%m-%d#[fg=${colors.primary_container},bg=default,bold] #[fg=${colors.primary_container},bg=default,bold]#[fg=${colors.on_primary_container},bg=${colors.primary_container},bold] %H:%M#[fg=${colors.primary_container},bg=default,bold]"

        set -g window-status-current-format '#[fg=${colors.primary},bg=default,bold,nounderscore]#I #[fg=${colors.on_surface},bold,nounderscore]#W #[fg=${colors.secondary},bold,nounderscore]#F'
        set -g window-status-format '#{?window_bell_flag,#[fg=${colors.error}],#[fg=${colors.outline}]}#I #W #{?window_bell_flag,,#F}'
      '';
      # }}}
    in
    {
      programs.tmux = {
        enable = true;
        baseIndex = 1;
        mouse = true;
        keyMode = "vi";
        prefix = "C-a";
        terminal = "tmux-256color";
        escapeTime = 0;
        historyLimit = 50000;
        customPaneNavigationAndResize = true;
        tmuxp.enable = true;

        extraConfig = lib.mkMerge [
          bindings
          keyboard
          bells
          theme
          statusbar
        ];
      };

      programs.fish.shellAbbrs = lib.mkIf config.programs.fish.enable (
        lib.mapAttrs (_: session: "tmuxp load ${session}") tmuxpAbbrs
      );

      xdg.configFile = lib.mkMerge [
        (lib.mapAttrs' (
          name: session:
          lib.nameValuePair "tmuxp/${name}.json" {
            text = builtins.toJSON ({ session_name = name; } // session);
          }
        ) tmuxpSessions)
        {
          "fish/functions/tp.fish" = lib.mkIf config.programs.fish.enable {
            text = ''
              function __tmuxp_workspaces
                  for file in ~/.config/tmuxp/*.{yaml,yml,json}
                      test -f "$file"; and path change-extension "" (path basename "$file")
                  end
              end

              function tp --description "Load a tmuxp workspace"
                  tmuxp load $argv
              end

              complete -c tp -f -a "(__tmuxp_workspaces)"
            '';
          };
        }
      ];
    };
}
