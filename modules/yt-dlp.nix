{ ... }:
{
  home.yt-dlp =
    { lib, config, ... }:
    {
      programs.yt-dlp = {
        enable = true;
        settings = {
          paths = "home:${config.xdg.userDirs.videos}";
          output = "\"%(title)s [%(id)s].%(ext)s\"";
          embed-metadata = true;
          embed-chapters = true;
          embed-thumbnail = true;
          embed-subs = true;
          sub-langs = "all,-live_chat";
          format-sort = "res,vcodec:av01:vp9.2:vp9:h264";
          merge-output-format = "mkv";
          concurrent-fragments = 4;
          retries = 10;
          fragment-retries = 10;
        };
      };

      xdg.configFile."fish/functions/ytgetplaylist.fish" = lib.mkIf config.programs.fish.enable {
        text = ''
          function ytgetplaylist --description "Print the playlist items of a yt-dlp supporting playlist" --wraps yt-dlp
              yt-dlp --flat-playlist --print title $argv
          end
        '';
      };
    };
}
