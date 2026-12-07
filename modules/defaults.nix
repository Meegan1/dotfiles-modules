{ lib, den, ... }:
{
  den.default.nixos.system.stateVersion = "25.11";
  den.default.darwin.system.stateVersion = 6;

  # flakes are required for everything here to work
  den.default.darwin.nix.settings.experimental-features = "nix-command flakes";

  den.default.includes = [
    den.batteries.inputs'
    den.batteries.define-user
  ];

  den.default.homeManager =
    { config, ... }:
    {
      home.stateVersion = "25.11";

      xdg.enable = true;

      # Let Home Manager install and manage itself.
      programs.home-manager.enable = true;

      home.sessionPath = [
        "${config.home.homeDirectory}/.bin"
        "${config.home.homeDirectory}/.local/bin"
      ];
    };

  # enable hm by default
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
}
