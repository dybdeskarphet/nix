{ inputs, ... }:
let
  common = import ./_common.nix;
in
{
  home.t3code =
    { pkgs, ... }:
    let
      llmPackages = common.mkLlmPackages inputs pkgs;
      t3code = llmPackages.t3code.override {
        providerPackages = [
          llmPackages.claude-code
          llmPackages.antigravity-cli
        ];
      };
    in
    {
      home.packages = [ t3code.desktop ];
    };
}
