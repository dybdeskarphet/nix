{ ... }:
{
  nixos.tailscale =
    {
      config,
      username,
      ...
    }:
    let
      extraFlags = [
        "--operator=${username}"
        "--accept-dns=false"
        "--ssh=false"
      ];
    in
    {
      sops.secrets."tailscale/auth_key" = { };

      services.tailscale = {
        enable = true;
        openFirewall = true;
        authKeyFile = config.sops.secrets."tailscale/auth_key".path;
        extraSetFlags = extraFlags;
        extraUpFlags = extraFlags;
      };
    };
}
