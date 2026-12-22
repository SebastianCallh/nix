{ config, inputs, ... }:
{
  flake.modules = {
    nixos.coding = {
      home-manager.sharedModules = [ config.flake.modules.homeManager.coding ];
    };

    homeManager.coding =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          gnumake
          jq

          # these are needed to build many python dependencies
          stdenv.cc.cc.lib
          zlib
          expat
          glib
        ];

        programs.claude-code = {
          enable = true;
          package = inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default;
        };
        programs.gh.enable = true;
      };
  };
}
