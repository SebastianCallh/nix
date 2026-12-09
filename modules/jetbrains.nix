{
  flake.modules.nixos = {
    datagrip =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.jetbrains.datagrip ];
      };

    pycharm =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.jetbrains.pycharm ];
      };
  };
}
