let
  gatewayPort = 39400;
  gatewayHost = "127.0.0.1";
  gatewayUrl = "http://${gatewayHost}:${toString gatewayPort}/mcp";

  policy = {
    allowCommands = [
      "git status"
      "git diff"
      "git log"
      "nix flake check"
      "nix flake show"
      "nix eval"
      "nix-instantiate --parse"
      "typst compile"
      "cargo check"
      "cargo test"
      "just --list"
      "rg"
      "fd"
    ];
    allowReadPaths = [
      "/nix/store"
      "/run/current-system"
    ];
    allowDomains = [
      "nixos.org"
      "wiki.nixos.org"
      "github.com"
    ];
    denyWritePaths = [ "/etc" ];
  };
in
{
  inherit gatewayHost gatewayPort gatewayUrl;

  sharedContext = ''
    - Clarify ambiguous intent briefly before acting instead of guessing.
    - Do not create or edit files unless explicitly asked; answer and discuss in chat when a prompt is exploratory.
    - Read relevant local files, configs, and errors before proposing fixes, and keep responses concise and unembellished.
    - Behind the MCP gateway (routing profiles via `gateway_set_profile`):
      - `research`: zotero, scholarmcp, fetch, memory
      - `nix`: nixos (options/packages/flakes), github, context7, fetch, memory
      - `coding`: serena, context7 (library docs), github (repos/issues/PRs/actions), fetch, memory
      - `default`: all backends (unrestricted)
      Use the right tool for the task—check the gateway when a backend genuinely fits better than ad-hoc shell/web calls.
    - Use context-mode (ctx_execute/ctx_search) when filtering or summarizing large outputs (logs, big JSON, long files/diffs); keep normal read/shell tools for small operations.
  '';

  mkLlmPackages = inputs: pkgs: inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  mkSkills = inputs: {
    caveman = inputs.caveman + "/skills/caveman";
    ultracave = inputs.caveman + "/skills/ultracave";
  };

  mkClientMcpServers =
    {
      pkgs,
      lib,
      inputs,
      includeContextMode ? true,
    }:
    {
      gateway = {
        type = "http";
        url = gatewayUrl;
      };
    }
    // lib.optionalAttrs includeContextMode {
      context-mode = {
        command = lib.getExe pkgs.nodejs;
        args = [ "${inputs.context-mode}/plugins/claude-code/server.mjs" ];
      };
    };

  mkAntigravityPermissions = homeDir: {
    allow =
      (map (c: "command(${c})") policy.allowCommands)
      ++ (map (p: "read_file(${p})") policy.allowReadPaths)
      ++ (map (d: "read_url(${d})") policy.allowDomains);
    ask = [ ];
    deny = [
      "command(rm -rf /)"
      "command(sudo )"
    ]
    ++ (map (p: "write_file(${p})") policy.denyWritePaths)
    ++ [ "read_file(${homeDir}/.ssh)" ];
  };

  mkClaudePermissions = extraAllow: {
    allow =
      (map (c: "Bash(${c}:*)") policy.allowCommands)
      ++ (map (p: "Read(/${p}/**)") policy.allowReadPaths)
      ++ (map (d: "WebFetch(domain:${d})") policy.allowDomains)
      ++ extraAllow;
    ask = [ ];
    deny = [
      "Bash(rm -rf /)"
      "Bash(rm -rf /*)"
      "Bash(sudo:*)"
    ]
    ++ (map (p: "Edit(/${p}/**)") policy.denyWritePaths)
    ++ [ "Read(~/.ssh/**)" ];
  };
}
