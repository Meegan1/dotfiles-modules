{ den, dotfiles-modules, inputs, ... }:
{
  flake-file.inputs = {
    meegbar = {
      url = "github:meegan1/meegbar";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  dotfiles-modules.meegbar = {
    homeManager =
      { pkgs, config, ... }:
      {
        home.packages = [
          inputs.meegbar.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];

        systemd.user.services.meegbar = {
          Install = {
            WantedBy = [ config.wayland.systemd.target ];
          };

          Unit = {
            Description = "Meegbar";
            After = [ config.wayland.systemd.target ];
            PartOf = [ config.wayland.systemd.target ];
          };

          Service = {
            ExecStart = "${inputs.meegbar.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/meegbar";
            Restart = "on-failure";
            RestartSec = "5s";
          };
        };
      };
  };
}
