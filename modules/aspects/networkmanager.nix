{
  dotfiles-modules.networkmanager = {
    nixos = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [
        networkmanagerapplet
      ];

      networking.networkmanager = {
        enable = true;

        wifi = {
          backend = "iwd";
          powersave = false;
        };
      };

      networking.wireless.iwd.settings = {
        Network = {
          EnableIPv6 = true;
        };
        DriverQuirks = {
          PowerSaveDisable = "*";
        };
      };

      boot.extraModprobeConfig = ''
        options iwlwifi power_save=0
        options iwlmvm power_scheme=1
      '';
    };
  };
}
