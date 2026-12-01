{ config, ... }:
let
  attach = {
    home-manager.sharedModules = [ config.flake.modules.homeManager.helix ];
  };
in
{
  flake.modules = {
    nixos.helix = attach;
    darwin.helix = attach;

    homeManager.helix =
      { pkgs, ... }:
      {
    programs.helix = {
      enable = true;
      defaultEditor = true;
      extraPackages = with pkgs; [
        ruff
        uv
        ty # used when the project does not lock its own ty
        marksman
        vscode-json-languageserver
        lazygit

        # Helix's built-in languages.toml already wires these up by binary
        # name, so installing them is enough.
        yaml-language-server # yaml, docker-compose
        helm-ls # helm templates (helm_ls)
        taplo # toml
        dockerfile-language-server # dockerfile (docker-langserver)
        docker-compose-language-service # docker-compose
      ];
    
      settings = {
        editor = {
          line-number = "relative";
          mouse = false;
          soft-wrap.enable = true;
  
          # try out the new experimental inline diagnostics
          end-of-line-diagnostics = "hint";
          inline-diagnostics = {
            cursor-line = "error";
          };
        };
        
        editor.cursor-shape = {
          insert = "bar";
          normal = "block";
          select = "underline";
        };
        
        editor.indent-guides = {
          render = true;
          character = "┆";
        };
        
        keys.normal = {
          # for some reason Esc does not work in this view, so you can't cancel commits. Awkward!
          # https://github.com/helix-editor/helix/discussions/12045
          # C-g = [":new" ":insert-output lazygit" ":buffer-close!" ":redraw"];
        };
      };
  
      languages = {
        language-server.ruff = {
          command = "${pkgs.ruff}/bin/ruff";
          args = ["server"];
        };

        # ty comes from the project's uv.lock, so the editor runs the checker
        # version CI runs, against the .venv of the checkout it was opened in.
        # Projects without ty in their lock fall back to the ty on PATH.
        language-server.ty = {
          command = "uv";
          args = ["run" "--no-sync" "ty" "server"];
        };

        language = [
          {
            name = "python";
            auto-format = true;
            language-servers = [
              {
                name = "ruff";
                only-features = ["format" "diagnostics"];
              }
              { name = "ty"; }
            ];
          }
          {
            # nil (from corepackages) gives diagnostics and completion but
            # has no formatter of its own. "-" makes nixfmt read stdin.
            name = "nix";
            auto-format = false;
            formatter = {
              command = "${pkgs.nixfmt}/bin/nixfmt";
              args = [ "-" ];
            };
          }
          {
            # marksman has no formatting support, so :format needs an
            # external formatter. mdformat reads stdin when given "-".
            name = "markdown";
            formatter = {
              command = "${pkgs.mdformat}/bin/mdformat";
              args = [ "-" ];
            };
          }
        ];
      };
    };
      };
  };
}
