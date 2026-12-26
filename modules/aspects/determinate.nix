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
    nixos = { ... }: {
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
