{ ... }:
{
  home.open-webui =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      host = "127.0.0.1";
      terminalPort = 8000;
      webuiPort = 8080;

      openTerminalStateDir = "${config.xdg.stateHome}/open-terminal";
      openTerminalKeyFile = "${openTerminalStateDir}/api-key";
      openTerminalLockFile = "${openTerminalStateDir}/.api-key.lock";

      webuiDataDir = "${config.xdg.dataHome}/open-webui";
      webuiCacheDir = "${config.xdg.cacheHome}/open-webui";

      mkdir = lib.getExe' pkgs.coreutils "mkdir";
      mktemp = lib.getExe' pkgs.coreutils "mktemp";
      chmod = lib.getExe' pkgs.coreutils "chmod";
      mv = lib.getExe' pkgs.coreutils "mv";
      tr = lib.getExe' pkgs.coreutils "tr";
      flock = lib.getExe' pkgs.util-linux "flock";
      openssl = lib.getExe pkgs.openssl;
      jq = lib.getExe pkgs.jq;

      ensureApiKey = ''
        umask 077
        ${mkdir} -p -m 700 ${lib.escapeShellArg openTerminalStateDir}
        exec 9>${lib.escapeShellArg openTerminalLockFile}
        ${flock} 9
        if [ ! -s ${lib.escapeShellArg openTerminalKeyFile} ]; then
          tmp="$(${mktemp} ${lib.escapeShellArg "${openTerminalStateDir}/api-key.XXXXXX"})"
          ${openssl} rand -hex 32 | ${tr} -d '\n' > "$tmp"
          ${chmod} 600 "$tmp"
          ${mv} "$tmp" ${lib.escapeShellArg openTerminalKeyFile}
        fi
        exec 9>&-
      '';

      startOpenTerminal = pkgs.writeShellScript "open-terminal-start" ''
        set -euo pipefail
        ${ensureApiKey}
        export OPEN_TERMINAL_API_KEY_FILE=${lib.escapeShellArg openTerminalKeyFile}
        exec ${lib.getExe pkgs.open-terminal} run --host ${lib.escapeShellArg host} --port ${toString terminalPort}
      '';

      startOpenWebui = pkgs.writeShellScript "open-webui-start" ''
        set -euo pipefail
        ${ensureApiKey}
        api_key="$(${tr} -d '\r\n' < ${lib.escapeShellArg openTerminalKeyFile})"
        export TERMINAL_SERVER_CONNECTIONS="$(
          ${jq} -cn \
            --arg url ${lib.escapeShellArg "http://${host}:${toString terminalPort}"} \
            --arg key "$api_key" \
            '[{
              id: "local",
              name: "Local Machine",
              enabled: true,
              url: $url,
              path: "/openapi.json",
              key: $key,
              auth_type: "bearer",
              config: { access_grants: [] }
            }]'
        )"
        ${mkdir} -p \
          ${lib.escapeShellArg "${webuiDataDir}/data"} \
          ${lib.escapeShellArg "${webuiDataDir}/static"} \
          ${lib.escapeShellArg "${webuiCacheDir}/hf_home"} \
          ${lib.escapeShellArg "${webuiCacheDir}/transformers_home"}
        cd ${lib.escapeShellArg webuiDataDir}
        exec ${lib.getExe pkgs.open-webui} serve --host ${lib.escapeShellArg host} --port ${toString webuiPort}
      '';
    in
    {
      systemd.user.services = {
        open-terminal = {
          Unit = {
            Description = "Open Terminal local API server";
            After = [ "network.target" ];
          };
          Service = {
            WorkingDirectory = config.home.homeDirectory;
            ExecStart = "${startOpenTerminal}";
            Restart = "on-failure";
            RestartSec = 5;
          };
          Install.WantedBy = [ "default.target" ];
        };

        open-webui = {
          Unit = {
            Description = "Open WebUI local server";
            After = [
              "network.target"
              "open-terminal.service"
            ];
            Wants = [ "open-terminal.service" ];
          };
          Service = {
            Environment = [
              "DATA_DIR=${webuiDataDir}/data"
              "STATIC_DIR=${webuiDataDir}/static"
              "HF_HOME=${webuiCacheDir}/hf_home"
              "SENTENCE_TRANSFORMERS_HOME=${webuiCacheDir}/transformers_home"
              "WEBUI_AUTH=False"
              "WEBUI_URL=http://${host}:${toString webuiPort}"
              "SCARF_NO_ANALYTICS=True"
              "DO_NOT_TRACK=True"
              "ANONYMIZED_TELEMETRY=False"
            ];
            ExecStart = "${startOpenWebui}";
            Restart = "on-failure";
            RestartSec = 5;
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
    };
}
