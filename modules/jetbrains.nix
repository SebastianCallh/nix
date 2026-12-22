{
  flake.modules.nixos = {
    datagrip =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.datagrip ];
      };

    pycharm =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.pycharm ];
      };
  };
}
