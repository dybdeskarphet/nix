{ ... }:
{
  home.sqlite =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      home.packages = with pkgs; [
        sqlite
        sqlitebrowser
      ];

      xdg.configFile."sqlite3/sqliterc".text = ''
        -- Beautiful UTF-8 box drawing tables
        .mode box

        -- Always show headers
        .headers on

        -- Visible NULL values
        .nullvalue '∅'

        -- Custom prompt
        .prompt "sqlite> " "... > "

        -- Query execution timer
        .timer on
      '';

      programs.yazi.settings = lib.mkIf config.programs.yazi.enable {
        opener.open_sqlitebrowser = [
          {
            run = "sqlitebrowser %s";
            desc = "Open with SQLite Browser";
            block = false;
          }
        ];

        open.prepend_rules = [
          {
            mime = "application/sqlite3";
            use = "open_sqlitebrowser";
          }
        ];
      };
    };
}
