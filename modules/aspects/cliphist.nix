{
  dotfiles-modules.cliphist = {
    homeManager =
      {
        pkgs,
        config,
        ...
      }:
      {
        home.packages = with pkgs; [
          cliphist
        ];

        systemd.user.services.cliphist = {
          Install = {
            WantedBy = [ config.wayland.systemd.target ];
          };

          Unit = {
            Description = "Cliphist store";
            After = [ config.wayland.systemd.target ];
            PartOf = [ config.wayland.systemd.target ];
          };

          Service = {
            ExecStart = pkgs.writeShellScript "cliphist-store" ''
              #!/bin/sh
              wl-paste --type text --watch cliphist store &&
              wl-paste --type image --watch cliphist store
            '';
            Restart = "on-failure";
            RestartSec = "5s";
          };
        };
      };
  };
}
