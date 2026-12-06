{
  inputs,
  lib,
  ...
}:
let
  description = ''
    Enable Determinate Nix on NixOS hosts.
  '';

  determinate = {
    name = "determinate-nix";
    description = description;

    # Section bodies are lazy functions, so forcing them during flake-file
    # generation is safe even before the consumer has the input; the
    # module-level `flake-file.inputs` declaration below adds it.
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
