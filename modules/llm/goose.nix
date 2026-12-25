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
    in
    {
      imports = [ inputs.goose.homeManagerModules.goose ];

      home.packages = [ llmPackages.claude-agent-acp ];

      home.file = lib.mapAttrs' (
        name: src: lib.nameValuePair ".agents/skills/${name}" { source = src; }
      ) (common.mkSkills inputs);

      programs.goose = {
        enable = true;
        package = inputs.goose.packages.${pkgs.stdenv.hostPlatform.system}.goose-cli;
        mutableSettings = true;

        hints = ''
          ${common.sharedContext}- Format chat replies as plain text for a raw terminal: do not use **bold**, _italic_, markdown headings, or unnecessary inline backticks in prose; use fenced code blocks only for multi-line code or commands.
        '';
        inherit recipes;

        settings = {
          GOOSE_CLI_THEME = "ansi";
          GOOSE_CLI_DARK_THEME = "base16-256";
          GOOSE_CLI_MIN_PRIORITY = 0.0;
          GOOSE_SHOW_FULL_OUTPUT = false;
          GOOSE_CLI_SHOW_COST = true;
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
        shellAbbrs.gs = "goose session";
      };
    };
}
