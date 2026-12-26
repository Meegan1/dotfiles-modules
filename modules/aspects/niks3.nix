{
  inputs,
  lib,
  dotfiles-modules,
  ...
}:
{
  flake-file.inputs.niks3.url = lib.mkDefault "github:mic92/niks3";
  flake-file.inputs.niks3-flake.url = lib.mkDefault "github:motion-12/niks3-flake";

  dotfiles-modules.niks3 = {
    homeManager =
      {
        pkgs,
        osConfig,
        config,
        ...
      }:
      let
        # The static CLI token is optional. Cache *reads* authenticate through
        # the per-user Keycloak netrc that the `niks3-flake` timer below keeps
        # fresh (no secret involved); the sops token + `serverUrl` only drive
        # the `niks3` CLI itself (`push`/`gc`). So add those CLI bits only when
        # both are present, and otherwise still enable the timer.
        hasNiks3Cli =
          inputs ? niks3
          && osConfig ? sops
          && osConfig.sops ? secrets
          && osConfig.sops.secrets ? "niks3-auth-token"
          && osConfig ? niks3
          && (osConfig.niks3.serverUrl or null) != null;
      in
      lib.optionalAttrs hasNiks3Cli {
        home.packages = [
          inputs.niks3.packages.${pkgs.stdenv.hostPlatform.system}.niks3
        ];

        home.sessionVariables = {
          NIKS3_SERVER_URL = osConfig.niks3.serverUrl;
        };

        # Symlink the host-provided sops secret to where niks3 expects it.
        xdg.configFile."niks3/auth-token".source =
          config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets."niks3-auth-token".path;
      }
      // lib.optionalAttrs (inputs ? niks3-flake) {
        # Keep the netrc token fresh. `manageNixConf = false`: letting
        # home-manager write `nix.conf` breaks on determinate (its
        # home-manager module pins `nix.package = null`, and home-manager
        # refuses to generate `nix.conf` while the package is null). The OS
        # section below points Nix/the determinate daemon at the netrc instead.
        imports = [ inputs.niks3-flake.homeManagerModules.default ];
        services.niks3-login = {
          enable = true;
          manageNixConf = false;
        };
      };

    os =
      {
        host,
        user,
        config,
        ...
      }:
      {
        options.niks3 = {
          serverUrl = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              NIKS3 server URL used by the `niks3` CLI (`push`/`gc`). Optional:
              cache reads authenticate through the per-user Keycloak netrc, so
              only the CLI needs this together with the `niks3-auth-token`
              secret.
            '';
          };

          substituters = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            description = "Substituters for the niks3 binary cache.";
          };

          trustedPublicKeys = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            description = "Trusted public keys for the niks3 binary cache.";
          };

          netrcFile = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              Path to the Nix netrc that `niks3-login` writes and that the OS
              Nix config points at, so the daemon reads the token directly
              (no reliance on trusted-user forwarding). Defaults to
              `<home>/.config/nix/netrc` for the including user; set `null` to
              leave the OS Nix config untouched.
            '';
          };
        };

        config = {
          # The home-manager `niks3-login` scheduler above writes its token to
          # `${XDG_CONFIG_HOME:-$HOME/.config}/nix/netrc`. Point the OS Nix at
          # the same file. Derive `<home>` from den's `host`/`user` context
          # (same rule as `den.batteries.define-user`), NOT from
          # `config.users.users`: NixOS's nix module derives `users.users` from
          # `nix.settings`, so reading the account here would make
          # `nix.settings.netrc-file` self-referential (infinite recursion).
          niks3.netrcFile =
            lib.mkDefault "${if host.class == "darwin" then "/Users" else "/home"}/${user.userName}/.config/nix/netrc";

          # Additive, so the niks3 cache composes with the host defaults
          # (`cache.nixos.org` + its signing key): a plain `substituters` /
          # `trusted-public-keys` assignment here would replace them.
          nix.settings = {
            extra-substituters = config.niks3.substituters;
            extra-trusted-public-keys = config.niks3.trustedPublicKeys;
          } // lib.optionalAttrs (config.niks3.netrcFile != null) {
            netrc-file = config.niks3.netrcFile;
          };
        };
      };

    # The determinate mirroring must live in the `darwin` class, not `os`:
    # `determinateNix` is a nix-darwin-only option, and `os` forwards to NixOS
    # too, where referencing it fails with "option does not exist" even under a
    # false `mkIf`.
    darwin =
      {
        host,
        user,
        config,
        ...
      }:
      let
        netrcFile = config.niks3.netrcFile;
      in
      {
        config = lib.mkMerge [
          # Determinate Nixd refuses to start if any `additionalNetrcSources`
          # entry is missing, and the netrc is written by a runtime user
          # process, so seed an empty, user-owned (0600) file at activation.
          # Named activation scripts are not run on their own — a built-in
          # script must source them — so `niks3-netrc` is hooked into
          # `launchd`, which runs after user creation and before launchd loads
          # the daemon. `[ ! -e ]` keeps an existing token: `niks3-login`
          # replaces the file via `mktemp`+`mv`.
          (lib.mkIf (netrcFile != null) {
            system.activationScripts = {
              niks3-netrc.text = ''
                netrc=${lib.escapeShellArg netrcFile}
                if [ ! -e "$netrc" ]; then
                  /usr/bin/install -d -o ${user.userName} -m 700 "$(dirname "$netrc")"
                  /usr/bin/install -o ${user.userName} -m 600 /dev/null "$netrc"
                fi
              '';

              launchd.text = lib.mkBefore ''
                ${config.system.activationScripts.niks3-netrc.source}
              '';
            };
          })

          (lib.mkIf (host.hasAspect dotfiles-modules.determinate) {
            determinateNix = {
              customSettings = {
                extra-substituters = config.niks3.substituters;
                extra-trusted-public-keys = config.niks3.trustedPublicKeys;
              };

              # Determinate Nixd reads extra netrc files from
              # `additionalNetrcSources`; it deliberately lists `netrc-file` as
              # a disallowed `customSettings` key (and nix-darwin's own
              # `nix.settings` is disabled under determinate), so this is the
              # supported way to make the daemon read the token.
              determinateNixd.authentication.additionalNetrcSources =
                lib.optionals (netrcFile != null) [ netrcFile ];
            };
          })
        ];
      };
  };
}
