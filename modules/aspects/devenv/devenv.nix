{
  inputs,
  lib,
  ...
}:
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

    # Determinate-managed darwin hosts read their daemon settings from
    # determinateNix.customSettings (nix.custom.conf); plain nix.settings
    # alone never reaches the running daemon there, so the cache has to be
    # configured in both places. Mirrors the niks3 aspect's own cache setup.
    darwin =
      {
        lib,
        options,
        ...
      }:
      let
        devenvCache = {
          extra-substituters = [ "https://devenv.cachix.org" ];
          extra-trusted-public-keys = [ "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=" ];
        };
      in
      {
        nix.settings = devenvCache;

        # Conditional import: the whole definition must not exist on darwin
        # hosts without the determinate aspect, else the eager option check
        # throws for the undefined `determinateNix` path.
        imports = lib.optional (options ? determinateNix) {
          determinateNix.customSettings = devenvCache;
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
