{ ... }:
{
  home.python =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      home.packages = with pkgs; [
        python3
        uv
      ];

      home.sessionVariables = {
        QT_API = "PyQt6";
      };

      xdg.configFile = {
        "matplotlib/matplotlibrc".text = ''
          backend: qtagg
        '';

        "fish/functions/ipynb2py.fish" = lib.mkIf config.programs.fish.enable {
          text = ''
            function ipynb2py --description "Convert Jupyter Notebook files to Python files"
                command uvx jupytext --to py:percent --update-metadata '{"jupytext": {"cell_markers": "\"\"\""}}' $argv[1]
            end
          '';
        };

        "fish/functions/py2ipynb.fish" = lib.mkIf config.programs.fish.enable {
          text = ''
            function py2ipynb --description 'Convert script to notebook and execute via uvx'
                if test (count $argv) -eq 0
                    echo "Usage: py2ipynb <file>" >&2
                    return 1
                end

                if not test -f "$argv[1]"
                    echo "Error: File '$argv[1]' not found." >&2
                    return 1
                end

                command uvx jupytext --set-kernel - --to notebook --execute "$argv[1]"
            end
          '';
        };
      };

      programs.yazi.settings = lib.mkIf (config.programs.yazi.enable && config.programs.fish.enable) {
        opener = {
          convert_to_py = [
            {
              run = "ipynb2py %s";
              desc = "Convert it to .py file";
              block = false;
            }
          ];
          convert_to_ipynb = [
            {
              run = "py2ipynb %s";
              desc = "Convert it to .ipynb file";
              block = false;
            }
          ];
        };

        open.prepend_rules = [
          {
            url = "*.ipynb";
            use = [
              "edit"
              "convert_to_py"
            ];
          }
          {
            mime = "text/script.python";
            use = [
              "edit"
              "convert_to_ipynb"
            ];
          }
        ];
      };
    };
}
