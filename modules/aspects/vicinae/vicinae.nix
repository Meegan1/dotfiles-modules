{
  dotfiles-modules.vicinae = {
    homeManager =
      {
        pkgs,
        config,
        ...
      }:
      {
        programs.vicinae = {
          enable = true;
        };

        home.file = {
          ".config/vicinae/vicinae.json" = {
            source = ./config.json;
          };
        };

        systemd.user.services.vicinae-server = {
          Install = {
            WantedBy = [ config.wayland.systemd.target ];
          };

          Unit = {
            Description = "Vicinae server";
            After = [ config.wayland.systemd.target ];
            PartOf = [ config.wayland.systemd.target ];
          };

          Service = {
            ExecStart = "${pkgs.vicinae}/bin/vicinae server";
            Restart = "on-failure";
            RestartSec = "5s";
          };

        };
      };
  };
}
