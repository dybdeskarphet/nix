{ ... }:
{
  # NixOS {{{
  nixos.network =
    {
      pkgs,
      env,
      lib,
      ...
    }:
    {
      # Main Initialization & Firewall {{{
      networking = {
        useNetworkd = true;
        wireless.iwd = {
          enable = true;
          settings.Settings.AutoConnect = true;
        };

        firewall = {
          enable = true;
          allowedTCPPorts = [
            8000
            8080
          ];
        };
      };
      # }}}

      # Network Settings {{{
      systemd.network.networks = {
        "10-home" = lib.mkIf (env.homeSSID != null) {
          matchConfig = {
            Type = "wlan";
            SSID = env.homeSSID;
          };
          networkConfig = {
            DHCP = "yes";
            IgnoreCarrierLoss = "3s";
          };
          dhcpV4Config = {
            SendHostname = true;
            Anonymize = false;
            RouteMetric = 600;
          };
          ipv6AcceptRAConfig.RouteMetric = 600;
        };

        "20-wired" = {
          matchConfig.Name = "en*";
          networkConfig.DHCP = "yes";
          dhcpV4Config.RouteMetric = 100;
          ipv6AcceptRAConfig.RouteMetric = 100;
        };

        "25-wireless" = {
          matchConfig.Type = "wlan";
          networkConfig = {
            DHCP = "yes";
            IgnoreCarrierLoss = "3s";
          };
          dhcpV4Config = {
            Anonymize = true;
            SendHostname = false;
            RouteMetric = 600;
          };
          ipv6AcceptRAConfig.RouteMetric = 600;
        };
      };
      # }}}

      # RFKill {{{
      systemd.services.rfkill-unblock = {
        description = "Unblock wireless devices on boot";
        wantedBy = [ "network-pre.target" ];
        before = [
          "network-pre.target"
          "iwd.service"
          "bluetooth.service"
        ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.util-linux}/bin/rfkill unblock all";
        };
      };
      # }}}

      # systemd-resolved {{{
      services.resolved = {
        enable = true;
        settings = {
          Resolve = {
            DNSOverTLS = true;
            DNSSEC = true;
            DNS = [ "9.9.9.9" ];
            FallbackDNS = [
              "1.0.0.1"
              "8.8.4.4"
            ];
          };
        };
      };
      # }}}
    };
  # }}}

  # Home Manager {{{
  home.network = { colors, ... }: {
    programs.impala = {
      enable = true;
      settings = {
        mode = "station";
        ascii = false;
        esc_quit = true;
        theme = {
          background = colors.surface_container;
          border = colors.primary;
          text_color = colors.on_surface;
          hidden_color = colors.on_surface_variant;
          info_color = colors.green;
          warning_color = colors.yellow;
          error_color = colors.error;
        };
      };
    };
  };
  # }}}
}

# -- vim: fdm=marker fdl=0
