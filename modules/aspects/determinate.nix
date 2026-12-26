{
  inputs,
  lib,
  ...
}:
let
  description = ''
    Enable Determinate Nix (NixOS and nix-darwin).
  '';

  determinate = {
    name = "determinate-nix";
    description = description;

    # Section bodies are lazy functions, so forcing them during flake-file
    # generation is safe even before the consumer has the input; the
    # module-level `flake-file.inputs` declaration below adds it.
    nixos =
      { lib, pkgs, ... }:
      {
        imports = [ inputs.determinate.nixosModules.default ];

        # The module forces `nix.package` to Determinate Nix and runs the
        # daemon as `determinate-nixd`. `determinate.enable` already defaults
        # to true, but set it so the intent survives a future default change.
        #
        # NOTE: the *first* switch must reach Determinate's cache or Nix is
        # built from source (~30min). Pass:
        #   --option extra-substituters https://install.determinate.systems
        #   --option extra-trusted-public-keys cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM=
        # Once on Determinate Nix >= 3.6.0 that substituter is configured for
        # you, so later switches need no extra flags.
        determinate.enable = true;

        # nixd owns /etc/nix/nix.conf; its own knobs live in
        # /etc/determinate/config.json. This is the only writer of that file —
        # the module writes it solely for `determinate.edgeCacheSubstituters`,
        # so setting that option as well would be a conflicting definition.
        environment.etc."determinate/config.json".text = builtins.toJSON {
          # Crash reporting defaults to Determinate's Sentry ingest; opt out.
          telemetry.sentry.endpoint = null;
        };

        # nixd also points the system-wide `nixpkgs` registry (and nix-path) at
        # its own flakehub weekly snapshot. nixpkgs' own module only sets this
        # with `lib.mkDefault`, and nixd uses `mkOverride 750`, so a plain
        # assignment here is what wins. Pin it back to the nixpkgs this system
        # is built from, so an ad-hoc `nix shell nixpkgs#…` matches the lock
        # instead of a drifting snapshot.
        nix.registry.nixpkgs.to = {
          type = "path";
          path = pkgs.path;
        };
      };

    darwin = { ... }: {
      imports = [ inputs.determinate.darwinModules.default ];

      determinateNix.enable = true;
    };

    homeManager = { ... }: {
      imports = [ inputs.determinate.homeManagerModules.default ];
    };
  };
in
{
  # Declared at the module level so consumers get the input on their next
  # `write-flake`; the aspect sections above contribute no config until it
  # exists.
  flake-file.inputs.determinate.url = lib.mkDefault "https://flakehub.com/f/DeterminateSystems/determinate/3";

  dotfiles-modules.determinate = determinate;
}
