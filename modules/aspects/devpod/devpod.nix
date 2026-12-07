{
  dotfiles-modules.devpod = {
    homeManager =
      { pkgs, lib, ... }:
      {
        # darwin installs devpod via homebrew (see below)
        home.packages = with pkgs;
          lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            devpod
            devpod-desktop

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
          ];
      };

    darwin =
      { ... }:
      {
        # homebrew comes via the nix-homebrew aspect
        homebrew.casks = [
          "devpod"
        ];
      };
  };
}
