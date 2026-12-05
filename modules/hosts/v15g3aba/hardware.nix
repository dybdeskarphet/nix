{ inputs, ... }:
{
  hosts.v15g3aba.nixos =
    { pkgs, ... }:
    {
      imports = [
        "${inputs.private}/hardware-configuration.nix"
      ];

      hardware.cpu.amd.updateMicrocode = true;

      boot = {
        initrd.kernelModules = [ "amdgpu" ];
        extraModprobeConfig = ''
          # realtek wi-fi stability
          options rtw88_pci disable_aspm=y
          options rtw88_core disable_lps_deep=y
        '';
        kernelParams = [
          "video=1920x1080"
          "acpi_backlight=native"
          "btusb.enable_autosuspend=0"
          "rfkill.default_state=1"
        ];
      };

      services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="net", KERNEL=="wl*", RUN+="${pkgs.iw}/bin/iw dev %k set power_save off"
        ACTION=="add", SUBSYSTEM=="rfkill", RUN+="${pkgs.util-linux}/bin/rfkill unblock all"
      '';
    };
}
