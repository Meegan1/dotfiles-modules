{
  dotfiles-modules.stremio = {
    homeManager =

      { pkgs, ... }:
      let
        stremio-service = pkgs.callPackage ./_stremio-service.nix { };
      in
      {
        home.packages = with pkgs; [
          # stremio
          stremio-service
        ];

        systemd.user.services.stremio-service = {
          Unit = {
            Description = "Stremio streaming service";
            After = [ "network.target" ];
          };

          Service = {
            ExecStart = "${stremio-service}/bin/stremio-service";
            Restart = "on-failure";
            RestartSec = "5s";
          };

          Install = {
            WantedBy = [ "default.target" ];
          };
        };
      };
  };
}
