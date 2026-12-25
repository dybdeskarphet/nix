{ inputs, ... }:
{
  flake-file.inputs.nix-index-database = {
    url = "github:nix-community/nix-index-database";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  nixos.nix =
    {
      pkgs,
      pkgs-stable,
      config,
      username,
      ...
    }:
    {
      imports = [ inputs.nix-index-database.nixosModules.nix-index ];

      # Nix & Packaging {{{
      nixpkgs.config.allowUnfree = true;

      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
        min-free = 5 * 1024 * 1024 * 1024;
        http-connections = 50;
        connect-timeout = 5;
        stalled-download-timeout = 10;
        download-buffer-size = 128 * 1024 * 1024;
        extra-substituters = [ "https://dybdeskarphet.cachix.org" ];
        extra-trusted-public-keys = [
          "dybdeskarphet.cachix.org-1:UaYEB7vtJsZOZBQPDy/wz7BPwadZhUsTrafpsqO3eaY="
        ];
        allowed-users = [
          "@wheel"
          username
        ];
      };

      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };

      nix.optimise = {
        automatic = true;
        dates = [ "weekly" ];
      };

      nix.registry.nixpkgs.flake = inputs.nixpkgs;
      programs.nix-index-database.comma.enable = true;

      programs.nh = {
        enable = true;
        flake = "${config.users.users.${username}.home}/code/nix";
      };

      # }}}

      # Overlays {{{
      nixpkgs.overlays = [
        (final: prev: {
          tabiew = pkgs-stable.tabiew;
        })
        (final: prev: {
          aggregateModules =
            modules:
            (prev.aggregateModules modules).overrideAttrs (old: {
              postBuild =
                builtins.replaceStrings
                  [ "xargs -d'\\n' cat >> modules.cer" ]
                  [ "while read -r cer; do if [ -f \"$cer\" ]; then cat \"$cer\"; fi; done >> modules.cer" ]
                  old.postBuild;
            });
        })
        (final: prev: {
          # Work around upstream localsend-1.18.0 wrapper quoting bug in LD_LIBRARY_PATH
          localsend = final.symlinkJoin {
            name = "localsend-${prev.localsend.version}";
            paths = [ prev.localsend ];
            nativeBuildInputs = [ final.makeWrapper ];
            postBuild = ''
              rm -f $out/bin/localsend_app
              makeWrapper ${prev.localsend}/bin/localsend_app $out/bin/localsend_app \
                --prefix LD_LIBRARY_PATH : "${
                  final.lib.makeLibraryPath [ final.zlib ]
                }:${prev.localsend}/app/localsend/lib"
            '';
            inherit (prev.localsend) meta;
          };
        })
      ];
      # }}}

      # Dynamic Linker & Docs {{{
      programs.nix-ld = {
        enable = true;
        libraries = with pkgs; [
          wayland
          glib
          libGL
          libxkbcommon
          fontconfig
          freetype
          dbus
          libx11
          alsa-lib
          libpulseaudio
          libogg
          libvorbis
          icu
        ];
      };

      documentation = {
        enable = true;
        man.enable = true;
        dev.enable = true;
      };
      # }}}
    };

  home.nix =
    { lib, config, ... }:
    {
      xdg.configFile."fish/functions/fish_command_not_found.fish" = lib.mkIf config.programs.fish.enable {
        text = ''
          function fish_command_not_found
              set -l cmd $argv[1]
              set -l pkgs (nix-locate --minimal --no-group --type x --type s --whole-name --at-root "/bin/$cmd" 2>/dev/null)

              if test -n "$pkgs"
                  echo "The program '$cmd' is available in:" >&2
                  for pkg in $pkgs
                      echo "  $pkg" >&2
                  end
                  echo "" >&2

                  if status is-interactive
                      read -l -P "Run with comma (, $argv)? [y/N] " confirm
                      if test "$confirm" = y -o "$confirm" = Y
                          , $argv
                          return $status
                      end
                  else
                      echo "Run it with: , $argv" >&2
                  end
              else
                  echo "$cmd: command not found" >&2
              end

              return 127
          end
        '';
      };
    };
}

# -- vim: fdm=marker fdl=0
