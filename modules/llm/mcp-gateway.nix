{ ... }:
let
  common = import ./_common.nix;
in
{
  home.mcp-gateway =
    {
      pkgs,
      lib,
      config,
      osConfig,
      ...
    }:
    let
      yaml = pkgs.formats.yaml { };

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

      backends = {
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

      gatewayConfig = yaml.generate "mcp-gateway.yaml" {
        server = {
          host = common.gatewayHost;
          port = common.gatewayPort;
        };

        auth.enabled = false;

        meta_mcp = {
          enabled = true;
          cache_tools = true;
          cache_ttl = "5m";
        };

        # Workaround for mcp-gateway v3.5.1: governor/quanta's raw-TSC clock can
        # wedge the default rate limiter after TSC warp/suspend, and ops.rs
        # misreports refusals as CircuitOpen (upstream #1101, #4628). Remove on
        # 4.x where #5839 retires rate_limit.enabled and drops the hidden default.
        failsafe.rate_limit.enabled = false;

        default_routing_profile = "default";

        routing_profiles = {
          default = {
            description = "All backends (unrestricted)";
          };

          research = {
            description = "Literature search, Zotero library, web fetching, and memory";
            allow_backends = [
              "zotero"
              "scholarmcp"
              "fetch"
              "memory"
            ];
          };

          nix = {
            description = "NixOS/Home Manager lookups, GitHub, library docs, web fetching, and memory";
            allow_backends = [
              "nixos"
              "github"
              "context7"
              "fetch"
              "memory"
            ];
          };

          coding = {
            description = "Semantic code navigation, library docs, GitHub, web fetching, and memory";
            allow_backends = [
              "serena"
              "context7"
              "github"
              "fetch"
              "memory"
            ];
          };
        };

        inherit backends;
      };

      servicePath = lib.makeBinPath [
        pkgs.uv
        pkgs.bun
        pkgs.nodejs
        pkgs.git
        pkgs.coreutils
      ];
    in
    {
      home.packages = [ pkgs.mcp-gateway ];

      xdg.configFile."mcp-gateway/gateway.yaml".source = gatewayConfig;

      home.sessionVariables.MCP_GATEWAY_CONFIG = "${config.xdg.configHome}/mcp-gateway/gateway.yaml";

      systemd.user.services.mcp-gateway = {
        Unit = {
          Description = "MCP Gateway (Meta-MCP multiplexer)";
          After = [ "network-online.target" ];
        };

        Service = {
          ExecStart = "${lib.getExe pkgs.mcp-gateway} --config ${gatewayConfig}";
          Restart = "on-failure";
          RestartSec = 3;
          Environment = [
            "PATH=${servicePath}:/run/current-system/sw/bin:/etc/profiles/per-user/${config.home.username}/bin"
          ];
        };

        Install.WantedBy = [ "default.target" ];
      };
    };
}
