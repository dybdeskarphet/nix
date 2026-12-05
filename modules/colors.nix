{
  inputs,
  env,
  ...
}:
let
  lib = inputs.nixpkgs.lib;
  pkgs = inputs.nixpkgs.legacyPackages.${env.system};

  # Matugen Palette {{{
  matugenCfg = (pkgs.formats.toml { }).generate "matugen-config.toml" {
    config = {
      fallback_color = "#808080";
      custom_colors = {
        red = { color = "#ff0000"; blend = true; };
        green = { color = "#00ff00"; blend = true; };
        yellow = { color = "#ffcc00"; blend = true; };
        blue = { color = "#0000ff"; blend = true; };
        magenta = { color = "#ff00ff"; blend = true; };
        cyan = { color = "#00ffff"; blend = true; };
      };
    };
    templates = { };
  };

  wallpaper = env.wallpaper or "";
  matugenTarget =
    if wallpaper != "" then
      ''image "${../assets/wallpapers + "/${baseNameOf wallpaper}"}" --source-color-index 0 --include-image-in-json false''
    else
      ''color hex "#808080"'';

  colorsJson = pkgs.runCommand "colors.json" { } ''
    run_matugen() {
      ${lib.getExe pkgs.matugen} ${matugenTarget} -c "${matugenCfg}" -m dark -t "$1" --dry-run -j hex > "$out"
    }

    run_matugen scheme-neutral
    if [ "$(${lib.getExe pkgs.jq} -r '.colors.source_color.dark.color' "$out")" = "#808080" ]; then
      run_matugen scheme-fidelity
    fi
  '';

  colors = lib.mapAttrs (_: v: v.dark.color) (builtins.fromJSON (builtins.readFile colorsJson)).colors;
  # }}}

  # Color Helpers {{{
  colorHelpers = rec {
    stripHash = lib.removePrefix "#";

    hexToRgb =
      hex:
      let
        clean = stripHash hex;
        byte = pos: lib.fromHexString (builtins.substring pos 2 clean);
      in
      {
        r = byte 0;
        g = byte 2;
        b = byte 4;
      };

    hexToRgba =
      alpha: hex:
      let
        rgb = hexToRgb hex;
      in
      "rgba(${toString rgb.r}, ${toString rgb.g}, ${toString rgb.b}, ${toString alpha})";

    rgba = hexToRgba;

    toCssDefineColors =
      palette:
      lib.concatStringsSep "\n" (lib.mapAttrsToList (name: hex: "@define-color ${name} ${hex};") palette);
  };
  # }}}
in
{
  _module.args = {
    inherit colors colorHelpers;
  };
}

# -- vim: fdm=marker fdl=0
