{
  dotfiles-modules.tridactyl = {
    homeManager =

      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          tridactyl-native
        ];

        home.file = {
          ".config/tridactyl" = {
            source = ./config;
          };
          ".mozilla/native-messaging-hosts/tridactyl.json" = {
            source = "${pkgs.tridactyl-native}/lib/mozilla/native-messaging-hosts/tridactyl.json";
          };
        };
      };
  };
}
