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

  mkContextModeServer =
    {
      pkgs,
      lib,
      inputs,
    }:
    {
      command = lib.getExe pkgs.nodejs;
      args = [ "${inputs.context-mode}/plugins/claude-code/server.mjs" ];
    };
in
{
  inherit gatewayHost gatewayPort gatewayUrl;

  sharedContext = ''
    - Clarify ambiguous intent briefly before acting instead of guessing.
    - Do not create or edit files unless explicitly asked; answer and discuss in chat when a prompt is exploratory.
    - Read relevant local files, configs, and errors before proposing fixes, and keep responses concise and unembellished.
    - Behind the MCP gateway: nixos (options/packages/flakes), context7 (library docs), github (repos/issues/PRs/actions), zotero, scholarmcp, serena, fetch, memory. Use the right tool for the task—check the gateway when a backend genuinely fits better than ad-hoc shell/web calls.
    - Use context-mode (ctx_execute/ctx_search) when filtering or summarizing large outputs (logs, big JSON, long files/diffs); keep normal read/shell tools for small operations.
  '';

  mkLlmPackages = inputs: pkgs: inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  mkSkills = inputs: {
    caveman = inputs.caveman + "/skills/caveman";
    ultracave = inputs.caveman + "/skills/ultracave";
  };

  mkGatewayBackends =
    {
      pkgs,
      lib,
      config,
      osConfig,
    }:
    let
      githubMcp = pkgs.writeShellScriptBin "github-mcp-server-wrapper" ''
        token_file="${osConfig.sops.secrets."github/mcp_token".path}"
        if [ -r "$token_file" ]; then
          IFS= read -r GITHUB_PERSONAL_ACCESS_TOKEN < "$token_file"
          export GITHUB_PERSONAL_ACCESS_TOKEN="''${GITHUB_PERSONAL_ACCESS_TOKEN%$'\r'}"
        fi
        exec ${lib.getExe pkgs.github-mcp-server} stdio --toolsets=default,actions "$@"
      '';

      mkBackend =
        {
          description,
          cmd,
          args ? [ ],
          env ? { },
        }:
        {
          inherit description;
          enabled = true;
          command = lib.concatStringsSep " " ([ cmd ] ++ args);
          timeout = "60s";
          stop_when_idle_for = "5m";
        }
        // lib.optionalAttrs (env != { }) { inherit env; };
    in
    {
      nixos = mkBackend {
        description = "NixOS, Home Manager, nixpkgs package, option, and flake lookups";
        cmd = lib.getExe pkgs.mcp-nixos;
      };

      context7 = mkBackend {
        description = "Up-to-date library and framework documentation lookups";
        cmd = lib.getExe' pkgs.bun "bunx";
        args = [
          "-y"
          "@upstash/context7-mcp"
        ];
      };

      scholarmcp = mkBackend {
        description = "Google Scholar literature search, paper metadata, and citation verification";
        cmd = lib.getExe' pkgs.bun "bunx";
        args = [
          "-y"
          "scholar-mcp"
          "--transport"
          "stdio"
        ];
      };

      serena = mkBackend {
        description = "Semantic code navigation and symbol-level editing";
        cmd = lib.getExe' pkgs.uv "uvx";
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

      zotero = mkBackend {
        description = "Local Zotero library search, PDFs, annotations, and BibTeX references";
        cmd = lib.getExe' pkgs.uv "uvx";
        args = [
          "zotero-mcp-server"
          "serve"
        ];
        env.ZOTERO_LOCAL = "true";
      };

      fetch = mkBackend {
        description = "Fetch web pages and articles as clean Markdown";
        cmd = lib.getExe pkgs.mcp-server-fetch;
      };

      github = mkBackend {
        description = "GitHub repositories, issues, pull requests, commits, and Actions";
        cmd = lib.getExe githubMcp;
      };

      memory = mkBackend {
        description = "Persistent local knowledge-graph memory across sessions";
        cmd = lib.getExe pkgs.mcp-server-memory;
        env.MEMORY_FILE_PATH = "${config.xdg.dataHome}/mcp-memory.jsonl";
      };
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
      context-mode = mkContextModeServer { inherit pkgs lib inputs; };
    };

  mkGooseExtensions =
    {
      pkgs,
      lib,
      inputs,
    }:
    let
      cm = mkContextModeServer { inherit pkgs lib inputs; };
    in
    {
      gateway = {
        name = "gateway";
        type = "streamable_http";
        uri = gatewayUrl;
        enabled = true;
        timeout = 300;
      };

      context-mode = {
        name = "context-mode";
        type = "stdio";
        cmd = cm.command;
        args = cm.args;
        enabled = true;
        timeout = 300;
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
