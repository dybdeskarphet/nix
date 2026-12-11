{ ... }:
{
  nixos.tailscale =
    {
      config,
      username,
      ...
    }:
    {
      sops.secrets."tailscale/auth_key" = { };

      services.tailscale = {
        enable = true;
        openFirewall = true;
        authKeyFile = config.sops.secrets."tailscale/auth_key".path;
        extraUpFlags = [
          "--operator=${username}"
          "--accept-dns=false"
        ];
      };
    };
}
