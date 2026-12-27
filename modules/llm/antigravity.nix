{ inputs, ... }:
let
  common = import ./_common.nix;
in
{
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
      llmPackages = common.mkLlmPackages inputs pkgs;
      primaryRgb = colorHelpers.hexToRgb colors.primary;
      primaryRgbSeq = "${toString primaryRgb.r};${toString primaryRgb.g};${toString primaryRgb.b}";
    in
    {
      programs.antigravity-cli = {
        enable = true;
        package = llmPackages.antigravity-cli;
        mutableSettings = true;

        settings = {
          colorScheme = "terminal";
          altScreenMode = "default";
          agentMode = "";
          enableTerminalSandbox = false;
          allowNonWorkspaceAccess = false;
          toolPermission = "request-review";
          artifactReviewPolicy = "asks-for-review";
          notifications = true;
        };

        permissions = common.mkAntigravityPermissions config.home.homeDirectory;
        mcpServers = common.mkClientMcpServers { inherit pkgs lib inputs; };
        skills = common.mkSkills inputs;
        context.AGENTS = common.sharedContext;
      };

      programs.fish = lib.mkIf config.programs.fish.enable {
        shellAbbrs.h = "how";

        functions.how = {
          description = "Generate a shell command and put it in the prompt buffer";
          body = ''
            set -lx AGY_HOW_COLOR "${primaryRgbSeq}"
            ${builtins.readFile ./how.fish}
          '';
        };
      };
    };
}
