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
    # Schedules the refresh with the library's home-manager module (systemd user
    # timer on Linux, launchd agent on Darwin) and puts `niks3-login` on $PATH.
    # `manageNixConf = false`: the OS section below owns `nix.conf`, and on
    # determinate home-manager may not manage it.
    homeManager =
      {
        pkgs,
        lib,
        osConfig,
        config,
        ...
      }:
      let
        # The static CLI token is optional. Cache *reads* authenticate through
        # the per-user OIDC netrc that the scheduler keeps fresh (no secret
        # involved); the sops token + `serverUrl` only drive the `niks3` CLI
        # itself (`push`/`gc`). So add those CLI bits only when both are present.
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
        imports = [ inputs.niks3-flake.homeManagerModules.default ];
        services.niks3-login = {
          enable = true;
          manageNixConf = false;
          inherit (osConfig.niks3)
            issuer
            clientId
            host
            netrcFile
            ;
        };
      }
      # Determinate Nix on darwin cannot point Nix at our netrc from the system
      # config: its nix-darwin module asserts that `netrc-file` is absent from
      # `determinateNix.customSettings` (it treats it as one of the "settings
      # Determinate Nix handles for you") and forces `nix.enable = false`,
      # taking nix-darwin out of `nix.conf` entirely. That leaves only
      # `additionalNetrcSources`, which Determinate Nixd reads once, at daemon
      # boot (DeterminateSystems/determinate#183) — useless for a netrc that
      # `niks3-login` rotates every few minutes.
      #
      # A *user*-level `netrc-file` sidesteps both: Nix marks settings read from
      # `~/.config/nix/nix.conf` as overridden and forwards them to the daemon
      # for trusted users, and the daemon hands the path to libcurl on every
      # request — so the rotated token is re-read each time. This requires the
      # user to be trusted by the daemon; both fleets already mirror
      # `trusted-users` into `determinateNix.customSettings`.
      #
      # `nix.package` must be non-null for Home Manager to generate nix.conf.
      # It is only used to validate that file, never installed into the profile.
      #
      # Gated the same way as the nix-darwin branch below: `osConfig ? ...`
      # keeps plain nix-darwin and NixOS hosts out of this path.
      // lib.optionalAttrs ((osConfig ? determinateNix) && osConfig.niks3.netrcFile != null) {
        nix = {
          settings.netrc-file = lib.mkDefault osConfig.niks3.netrcFile;
          # Forced, not `mkDefault`: Home Manager's own darwin base module sets
          # `nix.package = mkIf config.nix.enable config.nix.package` at normal
          # priority, and determinate forces that OS-side `nix.enable` false —
          # so the definition resolves to null and would beat a `mkDefault`.
          # `nix.package` is only used to validate the generated nix.conf here,
          # never installed into the profile.
          package = lib.mkForce pkgs.nix;

          # Home Manager owning this file collides with the hand-written
          # GitHub PAT these hosts keep in `~/.config/nix/nix.conf`
          # (`access-tokens`), so the token moves to a file included here.
          #
          # The token cannot simply move into `nix.settings`: it would land in
          # git and in the world-readable store. The netrc is not a substitute
          # either — Nix sends `access-tokens` as a preemptive Authorization
          # header, while libcurl only falls back to netrc after a 401, and
          # GitHub serves public repos with 200, so rate limits would still
          # apply. Keeping it in a 0600 file outside the store is the point.
          #
          # `!include` rather than `include` so the file may be absent, and the
          # path is absolute on purpose: a relative include resolves against
          # *this* file's directory, which is a store path.
          #
          # A host migrating from the old layout needs, once:
          #   mv ~/.config/nix/nix.conf ~/.config/nix/access-tokens.conf
          # (which is just the old file, token line and all).
          extraOptions = "!include ${config.home.homeDirectory}/.config/nix/access-tokens.conf";
        };

        # Pointing the daemon at *our* netrc hides nixd's, and nixd's is where
        # its non-niks3 credentials live: `/etc/nix/nix.conf` lists
        # `cache.flakehub.com`/`edge.cache.flakehub.com` as substituters and
        # authenticates them from `/nix/var/determinate/netrc`. With our
        # `netrc-file` override the daemon stops reading that file on our
        # connections, so FlakeHub Cache 401s and Nix disables it. Ours has to
        # be a superset of nixd's.
        #
        # The merge cannot happen in config: Nix has a single `netrc-file`, and
        # nix.conf's `!include` parses its input as nix.conf, not as netrc
        # (`machine ...` is a syntax error there). So it is performed here, at
        # every switch. Append-only and block-aware — a machine block already
        # present is never rewritten, so the niks3 token `niks3-login` just
        # rotated is left alone. Idempotent, and a no-op once nixd's blocks are
        # in place.
        #
        # `niks3-login` replaces the file via `mktemp`+`mv` every few minutes,
        # so a refresh landing inside the read/append window can drop an
        # append; the next switch re-adds it. That only matters right after a
        # FlakeHub re-login or token rotation, which is exactly what this
        # heals.
        home.activation.niks3NetrcMerge = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          src=/nix/var/determinate/netrc
          dst=${lib.escapeShellArg osConfig.niks3.netrcFile}

          if [ -r "$src" ]; then
            # The daemon reads $dst on every request; make sure it exists and
            # stays private. (The darwin activation seeds it too.)
            if [ ! -e "$dst" ]; then
              ${pkgs.coreutils}/bin/install -d -m 700 "$(${pkgs.coreutils}/bin/dirname "$dst")"
              ${pkgs.coreutils}/bin/install -m 600 /dev/null "$dst"
            fi

            # Blocks in $src whose `machine` name is absent from $dst.
            missing=$(
              ${pkgs.gawk}/bin/awk '
                FILENAME == ARGV[1] {
                  for (i = 1; i < NF; i++) if ($i == "machine") have[$(i + 1)] = 1
                  next
                }
                /^[[:space:]]*machine[[:space:]]/ {
                  name = $2
                  emit = !have[name]
                  if (emit) have[name] = 1
                }
                emit { print }
              ' "$dst" "$src"
            )

            if [ -n "$missing" ]; then
              printf '%s\n' "$missing" >> "$dst"
              ${pkgs.coreutils}/bin/chmod 600 "$dst"
            fi
          fi
        '';
      };

    os =
      {
        host,
        user,
        config,
        options,
        ...
      }:
      {
        options.niks3 = {
          serverUrl = lib.mkOption {
            type = lib.types.nullOr lib.types.str;
            default = null;
            description = ''
              NIKS3 server URL used by the `niks3` CLI (`push`/`gc`). Optional:
              cache reads authenticate through the per-user OIDC netrc, so only
              the CLI needs this together with the `niks3-auth-token` secret.
            '';
          };

          issuer = lib.mkOption {
            type = lib.types.str;
            description = "OIDC issuer URL (the provider realm) the login uses.";
          };

          clientId = lib.mkOption {
            type = lib.types.str;
            description = "OIDC client id used for the device-code flow.";
          };

          host = lib.mkOption {
            type = lib.types.str;
            description = "Cache host the netrc `machine` entry is written for.";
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

        config = lib.mkMerge [
          # Additive, so the niks3 cache composes with the host defaults
          # (`cache.nixos.org` + its signing key): a plain `substituters` /
          # `trusted-public-keys` assignment here would replace them. Active on
          # NixOS and plain nix-darwin; under determinate nix-darwin the daemon
          # ignores `nix.settings`, so the block below mirrors it instead.
          {
            # On Determinate Nix for NixOS this deliberately keeps `netrc-file`
            # rather than moving the netrc into nixd's
            # `/etc/determinate/config.json` (`authentication.additionalNetrcSources`).
            # nixd reads those sources only once, at daemon boot, and
            # `niks3-login` rewrites this netrc every few minutes as the
            # short-lived OIDC token rotates — so the merged copy would go
            # stale and niks3 reads would 401 until the daemon restarted.
            # Upstream: DeterminateSystems/determinate#183 (open). The merged
            # nixd netrc is also world-readable, which a cache token should
            # not be. The nix-darwin branch below *does* use nixd's option,
            # because there the netrc is seeded once at activation and is not
            # rotated on a timer.
            nix.settings = {
              extra-substituters = config.niks3.substituters;
              extra-trusted-public-keys = config.niks3.trustedPublicKeys;
            } // lib.optionalAttrs (config.niks3.netrcFile != null) {
              netrc-file = config.niks3.netrcFile;
            };
          }

          # Derive `<home>` from den's `host`/`user` context (same rule as
          # `den.batteries.define-user`), NOT from `config.users.users`: the nix
          # module derives `users.users` from `nix.settings`, so reading the
          # account here would make `nix.settings.netrc-file` self-referential
          # (infinite recursion).
          {
            niks3.netrcFile =
              lib.mkDefault "${if host.class == "darwin" then "/Users" else "/home"}/${user.userName}/.config/nix/netrc";
          }

          # Determinate Nix ignores nix-darwin's `nix.settings` (its daemon reads
          # `determinateNix.customSettings`), so mirror the cache there. nixd
          # reads these once, at daemon boot, which is fine — the substituter
          # list and its keys are static.
          #
          # Deliberately absent: `determinateNixd.authentication.additionalNetrcSources`.
          # nixd merges those sources into a world-readable netrc, once, at
          # daemon boot, so a rotating token is stale within its lifetime — and
          # listing one makes nixd refuse to start if the file is missing. The
          # netrc reaches the daemon through the user-level `netrc-file` set in
          # the home-manager section above instead: that is forwarded per
          # connection and re-read by libcurl on every request.
          #
          # Gated on the option existing rather than split into a separate
          # opt-in aspect. `lib.optionalAttrs` (not `mkIf`) is what makes that
          # safe: `mkIf` still registers the definition path when its condition
          # is false, so a plain nix-darwin host would fail with "The option
          # `determinateNix' does not exist"; `optionalAttrs` drops the
          # attribute before the module system sees it. And the probe must use
          # `options` (the declaration tree), never `config` — `config` is
          # self-referential and recurses.
          (lib.optionalAttrs (options ? determinateNix) {
            determinateNix.customSettings = {
              extra-substituters = config.niks3.substituters;
              extra-trusted-public-keys = config.niks3.trustedPublicKeys;
            };
          })
        ];
      };

    # Darwin-only: seed the netrc at activation so the path the user-level
    # `netrc-file` points at always exists — libcurl reads it on every request,
    # and `niks3-login` only writes a token once its timer has run. Named
    # activation scripts are not run on their own — a built-in script must
    # source them — so `niks3-netrc` is hooked into `launchd`, which runs after
    # user creation. `[ ! -e ]` keeps an existing token: `niks3-login` replaces
    # the file via `mktemp`+`mv`.
    darwin =
      {
        user,
        config,
        ...
      }:
      let
        netrcFile = config.niks3.netrcFile;
      in
      lib.mkIf (netrcFile != null) {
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
      };
  };
}
