{ inputs, ... }:
let
  common = import ./_common.nix;

  contextModeTools = map (t: "mcp__plugin_context-mode_context-mode__ctx_${t}") [
    "search"
    "index"
    "resume"
    "stats"
    "doctor"
  ];
in
{
  home.claude-code =
    {
      pkgs,
      lib,
      ...
    }:
    let
      llmPackages = common.mkLlmPackages inputs pkgs;

      mkLsp =
        command: args: langs:
        {
          inherit command;
          extensionToLanguage = lib.concatMapAttrs (lang: exts: lib.genAttrs exts (_: lang)) langs;
        }
        // lib.optionalAttrs (args != [ ]) { inherit args; };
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

          permissions = common.mkClaudePermissions contextModeTools;

          statusLine = {
            type = "command";
            command = lib.getExe llmPackages.ccstatusline;
            padding = 0;
            refreshInterval = 10;
          };
        };

        plugins.context-mode = "${inputs.context-mode}/plugins/claude-code";
        mcpServers = common.mkClientMcpServers {
          inherit pkgs lib inputs;
          includeContextMode = false;
        };
        skills = common.mkSkills inputs;
        context = common.sharedContext;

        lspServers = {
          python = mkLsp (lib.getExe' pkgs.basedpyright "basedpyright-langserver") [ "--stdio" ] {
            python = [
              ".py"
              ".pyi"
            ];
          };

          typescript = mkLsp (lib.getExe pkgs.typescript-language-server) [ "--stdio" ] {
            typescript = [
              ".ts"
              ".mts"
              ".cts"
            ];
            typescriptreact = [ ".tsx" ];
            javascript = [
              ".js"
              ".mjs"
              ".cjs"
            ];
            javascriptreact = [ ".jsx" ];
          };

          bash = mkLsp (lib.getExe pkgs.bash-language-server) [ "start" ] {
            shellscript = [
              ".sh"
              ".bash"
            ];
          };

          fish = mkLsp (lib.getExe pkgs.fish-lsp) [ "start" ] {
            fish = [ ".fish" ];
          };

          nix = mkLsp (lib.getExe pkgs.nixd) [ ] {
            nix = [ ".nix" ];
          };
        };
      };
    };
}
