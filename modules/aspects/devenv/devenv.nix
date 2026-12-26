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

    # NixOS and plain nix-darwin read the cache through `nix.settings`;
    # determinate-managed darwin hosts read `determinateNix.customSettings`, so
    # mirror it there too. Detected by the option existing rather than split
    # into a separate opt-in aspect:
    #   - `lib.optionalAttrs`, not `mkIf` — `mkIf` still registers the
    #     definition path when its condition is false, aborting a plain host;
    #   - probe `options`, not `config` (which is self-referential);
    #   - return the explicit `{ config = ...; }` module shape — a bare config
    #     attrset makes den evaluate the `options` module argument recursively.
    # The first two are explained in full in the niks3 aspect.
    darwin =
      { options, ... }:
      {
        config =
          {
            nix.settings = {
              extra-substituters = [ "https://devenv.cachix.org" ];
              extra-trusted-public-keys = [ "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=" ];
            };
          }
          // lib.optionalAttrs (options ? determinateNix) {
            determinateNix.customSettings = {
              extra-substituters = [ "https://devenv.cachix.org" ];
              extra-trusted-public-keys = [ "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=" ];
            };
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
