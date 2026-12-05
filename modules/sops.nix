{ inputs, ... }:
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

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

  home.sops =
    { lib, config, ... }:
    {
      xdg.configFile."fish/functions/sops-key-init.fish" = lib.mkIf config.programs.fish.enable {
        text = ''
          function sops-key-init --description "Derive root sops age key from an Ed25519 SSH private key"
              if test (count $argv) -ne 1; or not test -f "$argv[1]"
                  echo "Usage: sops-key-init <path-to-ed25519-private-key>" >&2
                  return 1
              end

              set -l ssh_key $argv[1]
              set -l key_dir /root/.config/sops/age
              set -l key_file "$key_dir/keys.txt"

              set -l derived (ssh-to-age -private-key -i "$ssh_key")
              or return 1

              sudo mkdir -p "$key_dir"
              and sudo chmod 700 "$key_dir"
              and printf '%s\n' "$derived" | sudo tee "$key_file" >/dev/null
              and sudo chmod 600 "$key_file"
              or return 1

              echo "Installed sops age key at $key_file"
              echo -n "Public key: "
              sudo age-keygen -y "$key_file"
          end
        '';
      };
    };
}
