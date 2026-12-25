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

        backends = common.mkGatewayBackends {
          inherit
            pkgs
            lib
            config
            osConfig
            ;
        };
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
