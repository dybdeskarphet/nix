{ ... }:
{
  # System Packages {{{
  nixos.packages =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        git
        wget
        curl
      ];
    };
  # }}}

  # Home Packages & Shell Abbrs {{{
  home.packages =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        jq
        ansible
        fzf
        keepassxc
        bun
        xcp
        fd
        hyprpicker
        ripgrep
        android-tools
        glib
        gsettings-desktop-schemas
        axel
        ffmpeg
        imagemagick
        obs-studio
        borgbackup
        mermaid-cli
        duf
        mediainfo
        pavucontrol
        wev
        sirikali
        gocryptfs
        matugen
        radeontop
        just
        gws
        google-cloud-sdk
      ];

      programs.fish.shellAbbrs = {
        cp = "xcp";
        find = "fd";
        hyprpicker = "hyprpicker -a";
        grep = "rg";
        df = "duf";
      };
    };
  # }}}
}

# -- vim: fdm=marker fdl=0
