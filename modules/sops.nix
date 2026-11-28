{ inputs, ... }:
{
  nixos.sops =
    { pkgs, ... }:
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      environment.systemPackages = with pkgs; [
        sops
        age
        ssh-to-age
      ];

      sops = {
        defaultSopsFile = "${inputs.private}/secrets.yaml";
        age.keyFile = "/root/.config/sops/age/keys.txt";
      };
    };
}
