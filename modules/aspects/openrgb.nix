{
  dotfiles-modules.openrgb = {
    nixos =
      {
        pkgs,
        ...
      }:
      {
        services.udev.packages = [ pkgs.openrgb ];
        boot.kernelModules = [ "i2c-dev" ];
        hardware.i2c.enable = true;

        environment.systemPackages = [
          pkgs.openrgb-with-all-plugins
        ];

        services.hardware.openrgb = {
          enable = true;
          motherboard = "intel";
          package = pkgs.openrgb-with-all-plugins;
        };
      };
  };
}
