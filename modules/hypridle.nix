{ ... }:
{
  home.hypridle =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      services.hypridle = {
        enable = true;

        settings = {
          general = {
            lock_cmd = lib.mkIf config.programs.hyprlock.enable "${pkgs.procps}/bin/pidof hyprlock || ${lib.getExe pkgs.hyprlock}";
            before_sleep_cmd = "${pkgs.systemd}/bin/loginctl lock-session";
          };

          listener = [
            {
              timeout = 300;
              on-timeout = "${pkgs.systemd}/bin/loginctl lock-session";
            }
            {
              timeout = 960;
              on-timeout = "${pkgs.systemd}/bin/systemctl suspend";
            }
          ];
        };
      };
    };
}
