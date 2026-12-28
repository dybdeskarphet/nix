{ ... }:
{
  nixos.hardware =
    { config, ... }:
    {
      hardware = {
        graphics.enable = true;
        enableRedistributableFirmware = true;
      };

      boot = {
        extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
        kernelModules = [ "v4l2loopback" ];
        extraModprobeConfig = ''
          options v4l2loopback devices=1 video_nr=10 card_label="Virtual Camera" exclusive_caps=1
        '';
      };

      environment.systemPackages = [ config.boot.kernelPackages.v4l2loopback.bin ];

      services.fstrim.enable = true;
      services.smartd = {
        enable = true;
        notifications = {
          systembus-notify.enable = true;
          wall.enable = true;
        };
      };

      services.logind.settings.Login = {
        HandlePowerKey = "poweroff";
        HandlePowerKeyLongPress = "halt";
      };

      security.rtkit.enable = true;
      services.pulseaudio.enable = false;
      services.pipewire = {
        enable = true;
        socketActivation = false;
        pulse.enable = true;
        wireplumber.enable = true;
        alsa = {
          enable = true;
          support32Bit = true;
        };
      };

      # start pipewire eagerly so audio/bar clients do not wait on lazy activation
      systemd.user.services.pipewire.wantedBy = [ "default.target" ];
      systemd.user.services.pipewire-pulse.wantedBy = [ "default.target" ];
    };
}
