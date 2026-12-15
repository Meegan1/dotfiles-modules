{ inputs, den, ... }:
{
  flake-file.inputs = {
    nixcord = {
      url = "github:4evy/nixcord";
      # nixcord pins the 26.05 release, whose packages still use the
      # deprecated stdenv.is* accessors; share our nixpkgs instead.
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  dotfiles-modules.discord = {
    includes = [
      (den.provides.unfree [ "discord" ])
    ];

    homeManager = {
      imports = [ inputs.nixcord.homeModules.nixcord ];
      programs.nixcord = {
        enable = true;
        discord.enable = false;
        discord.phoenix = {
          enable = true;
          sunbird = {
            enable = true;
            config.plugins = {
              call-timer.enable = true;
              ctrl-enter-send.enable = true;
            };
          };
        };
      };
    };
  };
}
