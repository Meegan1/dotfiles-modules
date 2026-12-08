{
  inputs,
  lib,
  ...
}:
{
  # lemonade was removed from nixpkgs as maintainerless (added 2026-11-23,
  # https://github.com/NixOS/nixpkgs/commit/a28e0cfe4844), but the server is
  # still in use, so vendor the recipe nixpkgs carried: last release-line
  # commit plus their dependency-bump patch.
  flake-file.inputs.lemonade-src = {
    url = "github:lemonade-command/lemonade/97ad2f7d63cbe6c696af36a754d399b4be4553bc";
    flake = false;
  };

  dotfiles-modules.lemonade = {
    homeManager =
      {
        inputs,
        pkgs,
        lib,
        ...
      }:
      let
        lemonade = pkgs.buildGoModule {
          pname = "lemonade";
          version = "1.1.1-unstable-2021-06-18";

          src = inputs.lemonade-src;

          patches = [
            (pkgs.fetchpatch {
              url = "https://github.com/lemonade-command/lemonade/commit/2b292b0c9d8dc57f73c30a58b3f0f790a953b212.patch";
              sha256 = "sha256-jUcOfsKu1IYa7arZuAvhuD0vw7JTmhzA/VLxOtAnbmI=";
            })
          ];

          vendorHash = "sha256-wjQfTKVNmehu4aU5425gS0YWKj53dosVSTLgdu9KjKc=";

          subPackages = [ "." ];

          meta = {
            description = "Remote utility tool that to copy, paste and open browsers over TCP";
            homepage = "https://github.com/lemonade-command/lemonade/";
            license = lib.licenses.mit;
            mainProgram = "lemonade";
          };
        };
      in
      {
        home.packages = [ lemonade ];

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
            ExecStart = "${lemonade}/bin/lemonade server";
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
              "${lemonade}/bin/lemonade"
              "server"
            ];
            KeepAlive = true;
            RunAtLoad = true;
          };
        };
      };
  };
}
