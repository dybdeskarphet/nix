{ inputs, ... }:
let
  sharedContext = ''
    - Clarify ambiguous intent briefly before acting instead of guessing.
    - Do not create or edit files unless explicitly asked; answer and discuss in chat when a prompt is exploratory.
    - Read relevant local files, configs, and errors before proposing fixes, and keep responses concise and unembellished.
  '';

  mkCommonMcpServers =
    { pkgs, lib }:
    {
      nixos = {
        command = lib.getExe pkgs.mcp-nixos;
      };

      context7 = {
        command = lib.getExe' pkgs.bun "bunx";
        args = [
          "-y"
          "@upstash/context7-mcp"
        ];
      };

      scholarmcp = {
        command = lib.getExe' pkgs.bun "bunx";
        args = [
          "-y"
          "scholar-mcp"
          "--transport"
          "stdio"
        ];
      };
    };
in
{
  # Flake Inputs {{{
  flake-file.inputs = {
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    context-mode = {
      url = "github:mksglu/context-mode";
      flake = false;
    };
  };
  # }}}

  # Antigravity {{{
  home.antigravity =
    {
      pkgs,
      lib,
      config,
      colors,
      colorHelpers,
      ...
    }:
    let
      primaryRgb = colorHelpers.hexToRgb colors.primary;
      primaryRgbSeq = "${toString primaryRgb.r};${toString primaryRgb.g};${toString primaryRgb.b}";
    in
    {
      programs.antigravity-cli = {
        enable = true;
        package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.antigravity-cli;
        mutableSettings = true;
        settings = {
          colorScheme = "terminal";
          altScreenMode = "default";
          agentMode = "";
          enableTerminalSandbox = false;
          allowNonWorkspaceAccess = false;
          toolPermission = "request-review";
          artifactReviewPolicy = "asks-for-review";
        };

        permissions = {
          allow = [
            "command(git status)"
            "command(git diff)"
            "command(git log)"
            "command(nix flake check)"
            "command(nix eval)"
            "command(nix-instantiate --parse)"
            "command(rg)"
            "command(fd)"
            "read_file(/nix/store)"
            "read_file(/run/current-system)"
            "read_url(nixos.org)"
            "read_url(wiki.nixos.org)"
            "read_url(github.com)"
          ];
          ask = [ ];
          deny = [
            "command(rm -rf /)"
            "command(sudo )"
            "write_file(/etc)"
            "read_file(${config.home.homeDirectory}/.ssh)"
          ];
        };

        mcpServers = (mkCommonMcpServers { inherit pkgs lib; }) // {
          serena = {
            command = lib.getExe' pkgs.uv "uvx";
            args = [
              "--from"
              "git+https://github.com/oraios/serena"
              "serena"
              "start-mcp-server"
              "--context"
              "ide-assistant"
              "--open-web-dashboard"
              "False"
            ];
          };
        };

        context = {
          AGENTS = sharedContext;
        };
      };

      programs.fish = lib.mkIf config.programs.fish.enable {
        shellAbbrs.h = "how";

        functions.how = {
          description = "Generate a shell command and put it in the prompt buffer";
          body = ''
            set -l effort high

            while test (count $argv) -gt 0
                switch $argv[1]
                    case -l
                        set effort low
                        set -e argv[1]
                    case -m
                        set effort medium
                        set -e argv[1]
                    case -h
                        set effort high
                        set -e argv[1]
                    case --
                        set -e argv[1]
                        break
                    case '*'
                        break
                end
            end

            set -l query "$argv"
            if test -z "$query"
                return 1
            end

            set -l cmd (AGY_HOW_COLOR="${primaryRgbSeq}" agy-how "$effort" "$query" | string collect | string trim)
            set -l rc $pipestatus[1]

            if test $rc -eq 0 -a -n "$cmd"
                commandline -r -- "$cmd"
                commandline -f repaint
            end
          '';
        };
      };
    };
  # }}}

  # Claude Code {{{
  home.claude-code =
    {
      pkgs,
      lib,
      ...
    }:
    let
      llmPackages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      home.packages = [
        pkgs.nodejs
        llmPackages.ccstatusline
        llmPackages.claude-agent-acp
      ];

      programs.claude-code = {
        enable = true;
        package = llmPackages.claude-code;
        mutableSettings = true;

        settings = {
          attribution = {
            commit = "";
            pr = "";
            sessionUrl = false;
          };

          permissions = {
            allow = [
              "Bash(git status:*)"
              "Bash(git diff:*)"
              "Bash(git log:*)"
              "Bash(nix flake check:*)"
              "Bash(nix eval:*)"
              "Bash(nix-instantiate --parse:*)"
              "Bash(rg:*)"
              "Bash(fd:*)"
              "Read(//nix/store/**)"
              "Read(//run/current-system/**)"
              "WebFetch(domain:nixos.org)"
              "WebFetch(domain:wiki.nixos.org)"
              "WebFetch(domain:github.com)"
              "mcp__plugin_context-mode_context-mode__ctx_search"
              "mcp__plugin_context-mode_context-mode__ctx_index"
              "mcp__plugin_context-mode_context-mode__ctx_resume"
              "mcp__plugin_context-mode_context-mode__ctx_stats"
              "mcp__plugin_context-mode_context-mode__ctx_doctor"
            ];
            ask = [ ];
            deny = [
              "Bash(rm -rf /)"
              "Bash(rm -rf /*)"
              "Bash(sudo:*)"
              "Edit(//etc/**)"
              "Read(~/.ssh/**)"
            ];
          };

          statusLine = {
            type = "command";
            command = lib.getExe llmPackages.ccstatusline;
            padding = 0;
            refreshInterval = 10;
          };
        };

        plugins = {
          context-mode = "${inputs.context-mode}/plugins/claude-code";
        };

        mcpServers = mkCommonMcpServers { inherit pkgs lib; };

        lspServers = {
          python = {
            command = lib.getExe' pkgs.basedpyright "basedpyright-langserver";
            args = [ "--stdio" ];
            extensionToLanguage = {
              ".py" = "python";
              ".pyi" = "python";
            };
          };

          typescript = {
            command = lib.getExe pkgs.typescript-language-server;
            args = [ "--stdio" ];
            extensionToLanguage = {
              ".ts" = "typescript";
              ".tsx" = "typescriptreact";
              ".mts" = "typescript";
              ".cts" = "typescript";
              ".js" = "javascript";
              ".jsx" = "javascriptreact";
              ".mjs" = "javascript";
              ".cjs" = "javascript";
            };
          };

          bash = {
            command = lib.getExe pkgs.bash-language-server;
            args = [ "start" ];
            extensionToLanguage = {
              ".sh" = "shellscript";
              ".bash" = "shellscript";
            };
          };

          fish = {
            command = lib.getExe pkgs.fish-lsp;
            args = [ "start" ];
            extensionToLanguage = {
              ".fish" = "fish";
            };
          };

          nix = {
            command = lib.getExe pkgs.nixd;
            extensionToLanguage = {
              ".nix" = "nix";
            };
          };
        };

        context = sharedContext;
      };
    };
  # }}}

  # AionUi {{{
  home.aionui =
    {
      pkgs,
      lib,
      ...
    }:
    let
      aionui = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.aionui;
    in
    {
      home.packages = [ aionui ];

      xdg.desktopEntries.aionui = {
        name = "AionUi";
        genericName = "AI Agent Workspace";
        comment = aionui.meta.description;
        exec = lib.getExe aionui;
        icon = "${aionui}/libexec/aionui/electron-dist/resources/app/resources/app.png";
        terminal = false;
        categories = [
          "Development"
          "Utility"
        ];
      };
    };
  # }}}
}

# -- vim: fdm=marker fdl=0
