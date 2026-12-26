{ inputs, ... }:
let
  common = import ./_common.nix;
  recipes = import ./_recipes.nix { inherit inputs; };
in
{
  # Keep upstream flake.lock nixpkgs so Cachix hits instead of rebuilding from source.
  flake-file.inputs.goose.url = "github:dybdeskarphet/goose/feat/config-acp-agents";

  home.goose =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      llmPackages = common.mkLlmPackages inputs pkgs;

      pythonEnv = pkgs.python3.withPackages (p: [ p.pyyaml ]);
      gooseCatalog = pkgs.writeScriptBin "goose-catalog" ''
        #!${pythonEnv}/bin/python3
        ${builtins.readFile ./goose-catalog.py}
      '';
      catalogBin = lib.getExe gooseCatalog;
      fzf = lib.getExe pkgs.fzf;
    in
    {
      imports = [ inputs.goose.homeManagerModules.goose ];

      home.packages = [
        llmPackages.claude-agent-acp
        gooseCatalog
      ];

      home.file = lib.mapAttrs' (
        name: src: lib.nameValuePair ".agents/skills/${name}" { source = src; }
      ) (common.mkSkills inputs);

      programs.goose = {
        enable = true;
        package = inputs.goose.packages.${pkgs.stdenv.hostPlatform.system}.goose-cli;
        mutableSettings = true;

        hints = ''
          ${common.sharedContext}- Format chat replies as plain text for a raw terminal:
            - Do not use markdown formatting: no **bold**, _italic_, # headings, > blockquotes, markdown tables, or inline backticks in prose.
            - Write file paths, URLs, and line references as plain text (e.g. path/to/file.nix:42), never as markdown links like [label](file://...) or [label](https://...).
            - Use fenced code blocks only for multi-line code or commands.
            - Use plain ASCII freely for structure and readability (e.g. -, *, ->, =>, |, +, =, dividers, trees, boxes, and diagrams) instead of Unicode emojis or decorative symbols.
        '';
        inherit recipes;

        settings = {
          GOOSE_CLI_THEME = "ansi";
          GOOSE_CLI_DARK_THEME = "base16-256";
          GOOSE_CLI_MARKDOWN_RENDERER = {
            command = lib.getExe pkgs.glow;
            tool_args = [
              "-s"
              "dark"
              "-w"
              "0"
            ];
          };
          GOOSE_CLI_MIN_PRIORITY = 0.0;
          GOOSE_SHOW_FULL_OUTPUT = false;
          GOOSE_CLI_SHOW_COST = false;
          GOOSE_CLI_SHOW_THINKING = true;
          GOOSE_CLI_BELL = true;
          GOOSE_CLI_NEWLINE_KEY = "j";
          GOOSE_PROMPT_EDITOR = "nvim";
          GOOSE_PROMPT_EDITOR_ALWAYS = false;
          GOOSE_THINKING_EFFORT = "high";
          GOOSE_MODE = "approve";

          active_provider = "claude-acp";
          providers = {
            claude-acp = {
              enabled = true;
              configured = true;
              model = "current";
            };
            agy = {
              enabled = true;
              configured = true;
              model = "current";
            };
          };

          acp_agents.agy = {
            command = lib.getExe llmPackages.antigravity-cli;
            args = [
              "acp"
              "--stdio"
              "--process-per-session"
            ];
            display_name = "Antigravity ACP";
            description = "Use goose with your Google Antigravity CLI subscription via agy acp.";
            model_config_option_id = "model";
            mode_mapping = {
              auto = [ "auto" ];
              approve = [ "default" ];
              smart_approve = [ "accept-edits" ];
            };
            supports_refresh = true;
          };

          slash_commands = map (name: {
            command = name;
            recipe_path = "${config.xdg.configHome}/goose/recipes/${name}.yaml";
          }) (builtins.attrNames recipes);

          extensions = common.mkGooseExtensions { inherit pkgs lib inputs; };
        };
      };

      programs.fish = lib.mkIf config.programs.fish.enable {
        functions = {
          gs = {
            description = "Start a Goose session with optional [provider] [model] [effort]";
            body = ''
              set -l positional
              set -l extra

              while test (count $argv) -gt 0
                  switch $argv[1]
                      case --
                          set -e argv[1]
                          set extra $argv
                          break
                      case '-*'
                          set extra $argv
                          break
                      case '*'
                          if test (count $positional) -lt 3
                              set -a positional $argv[1]
                              set -e argv[1]
                          else
                              set extra $argv
                              break
                          end
                  end
              end

              if test (count $positional) -ge 1
                  set -fx GOOSE_PROVIDER $positional[1]
              end
              if test (count $positional) -ge 2
                  set -fx GOOSE_MODEL $positional[2]
              end
              if test (count $positional) -ge 3
                  set -fx GOOSE_THINKING_EFFORT $positional[3]
              end

              goose session $extra
            '';
          };

          gsi = {
            description = "Interactively pick Goose provider, model, and effort with fzf";
            body = ''
              if test (count $argv) -gt 0; and contains -- $argv[1] -r --refresh
                  ${catalogBin} refresh
                  or return 1
                  set -e argv[1]
              end

              set -l provider (${catalogBin} providers | ${fzf} --prompt="provider> " --height=~40% --reverse)
              or return 1

              set -l model_line (${catalogBin} models "$provider" --with-names | ${fzf} --delimiter="\t" --with-nth=1,2 --prompt="model ($provider)> " --height=~40% --reverse)
              or return 1
              set -l model (string split \t -- "$model_line")[1]

              set -l efforts (${catalogBin} efforts "$provider" --with-names)
              if test (count $efforts) -gt 0
                  set -l effort_line (printf '%s\n' $efforts | ${fzf} --delimiter="\t" --with-nth=1,2 --prompt="effort ($provider/$model)> " --height=~40% --reverse)
                  or return 1
                  set -l effort (string split \t -- "$effort_line")[1]
                  gs "$provider" "$model" "$effort" $argv
              else
                  gs "$provider" "$model" $argv
              end
            '';
          };
        };

        completions.gs = ''
          function __gs_pos_tokens
              set -l tokens (commandline -opc)
              set -e tokens[1]
              for tok in $tokens
                  if test "$tok" = --; or string match -qr '^-' -- "$tok"
                      break
                  end
                  printf '%s\n' "$tok"
              end
          end

          function __gs_models
              set -l pos (__gs_pos_tokens)
              test (count $pos) -ge 1; or return
              ${catalogBin} models "$pos[1]" --with-names --no-refresh
          end

          function __gs_efforts
              set -l pos (__gs_pos_tokens)
              test (count $pos) -ge 1; or return
              ${catalogBin} efforts "$pos[1]" --with-names --no-refresh
          end

          complete -c gs -f -n 'test (count (__gs_pos_tokens)) -eq 0' -a '(${catalogBin} providers --no-refresh)'
          complete -c gs -f -n 'test (count (__gs_pos_tokens)) -eq 1' -a '(__gs_models)'
          complete -c gs -f -n 'test (count (__gs_pos_tokens)) -eq 2' -a '(__gs_efforts)'
        '';
      };
    };
}
