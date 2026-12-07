{ inputs, lib, ... }:
{

  # Do NOT override devenv's nixpkgs: devenv's CI builds its packages against
  # its own lockfile and pushes them to devenv.cachix.org. Following our
  # nixpkgs produces drv hashes that exist nowhere and get rebuilt from source.
  flake-file.inputs.devenv.url = lib.mkDefault "github:cachix/devenv";

  dotfiles-modules.devenv = {
    nixos = {
      nix.settings = {
        extra-substituters = [ "https://devenv.cachix.org" ];
        extra-trusted-public-keys = [ "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=" ];
      };
    };

    # Plain nix.settings only: on determinate-managed darwin hosts the
    # daemon reads determinateNix.customSettings, which this aspect cannot
    # set — an if-gated value still registers the definition path (and
    # throws when the determinate aspect is absent), and probing the
    # option tree recurses. Determinate-managed darwin hosts must mirror
    # this cache into determinateNix.customSettings host-side instead
    # (see the niks3 aspect's host-mirror pattern and the fleet's
    # artemis host aspect).
    darwin = {
      nix.settings = {
        extra-substituters = [ "https://devenv.cachix.org" ];
        extra-trusted-public-keys = [ "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=" ];
      };
    };

    homeManager =
      { pkgs, ... }: # home-manager module args
      {
        home.packages = [
          inputs.devenv.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];

        xdg.configFile = {
          "devenv/config.yaml".text = lib.generators.toYAML { } {
            version = 1;
            shell.prompt_prefix = false;
            tui.statusline.enabled = false;
          };

          "process-compose/theme.yaml".source =
            (pkgs.fetchFromGitHub {
              owner = "catppuccin";
              repo = "process-compose";
              rev = "b0c48aa07244a8ed6a7d339a9b9265a3b561464d"; # Pin to a specific commit for reproducibility
              hash = "sha256-uqJR9OPrlbFVnWvI3vR8iZZyPSD3heI3Eky4aFdT0Qo=";
            })
            + "/themes/catppuccin-mocha.yaml";

          "process-compose/settings.yaml".text = ''
            theme: Custom Style
          '';
        };

        programs.zsh.initContent = ''
          eval "$(devenv hook zsh)"
        '';
      };
  };
}
