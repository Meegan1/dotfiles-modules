{
  dotfiles-modules.lemonade = {
    homeManager =
      { pkgs, lib, ... }:
      {
        home.packages = [ pkgs.lemonade ];

        home.file = {
          ".config/lemonade.toml" = {
            source = ./lemonade.toml;
          };
        };

        systemd.user.services.lemonade = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          Unit = {
            Description = "Lemonade server";
            After = "network.target";
          };

          Service = {
            ExecStart = "${pkgs.lemonade}/bin/lemonade server";
            Restart = "always";
          };

          Install = {
            WantedBy = [ "default.target" ];
          };
        };

        launchd.agents.lemonade = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          enable = true;
          config = {
            ProgramArguments = [
              "${pkgs.lemonade}/bin/lemonade"
              "server"
            ];
            KeepAlive = true;
            RunAtLoad = true;
          };
        };
      };
  };
}
