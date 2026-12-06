{den, ...}:
{
  dotfiles-modules.waybar = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          waybar
        ];

        home.file = {
          ".config/waybar" = {
            source = ./config;
          };
        };
      };
  };
}
