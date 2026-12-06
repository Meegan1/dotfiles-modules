{
  dotfiles-modules.devpod = {
    homeManager =
      { pkgs, lib, ... }:
      {
        home.packages = with pkgs;
          [
            devpod

            (writeShellApplication {
              name = "nvim-devpod";

              runtimeInputs = [
                devpod
              ];

              text = builtins.readFile ./scripts/nvim-devpod.sh;
            })
            (writeShellApplication {
              name = "nvim-devcontainer-json";

              runtimeInputs = [
                jq
              ];

              text = builtins.readFile ./scripts/nvim-devcontainer-json.sh;
            })
          ]
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            devpod-desktop
          ];
      };
  };
}
