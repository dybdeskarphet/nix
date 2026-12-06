{
  inputs,
  lib,
  config,
  ...
}:
let
  pkgs = inputs.nixpkgs.legacyPackages.${builtins.head config.systems};

  # Matugen Palette {{{
  matugenCfg = (pkgs.formats.toml { }).generate "matugen-config.toml" {
    config = {
      fallback_color = "#808080";
      custom_colors =
        lib.mapAttrs
          (_: color: {
            inherit color;
            blend = true;
          })
          {
            red = "#ff0000";
            green = "#00ff00";
            yellow = "#ffcc00";
            blue = "#0000ff";
            magenta = "#ff00ff";
            cyan = "#00ffff";
          };
    };
    templates = { };
  };

  wallpaper = config.env.wallpaper or null;
  matugenTarget =
    if wallpaper != null && wallpaper != "" then
      ''image "${
        ../assets/wallpapers + "/${baseNameOf wallpaper}"
      }" --source-color-index 0 --include-image-in-json false''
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

  colors =
    lib.mapAttrs (_: v: v.dark.color)
      (builtins.fromJSON (builtins.readFile colorsJson)).colors;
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

    rgba =
      alpha: hex:
      let
        rgb = hexToRgb hex;
      in
      "rgba(${toString rgb.r}, ${toString rgb.g}, ${toString rgb.b}, ${toString alpha})";

    toCssDefineColors =
      palette:
      lib.concatStringsSep "\n" (lib.mapAttrsToList (name: hex: "@define-color ${name} ${hex};") palette);
  };
  # }}}
in
{
  options.colors = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = colors;
    readOnly = true;
  };

  options.colorHelpers = lib.mkOption {
    type = lib.types.attrsOf lib.types.anything;
    default = colorHelpers;
    readOnly = true;
  };
}

# -- vim: fdm=marker fdl=0
