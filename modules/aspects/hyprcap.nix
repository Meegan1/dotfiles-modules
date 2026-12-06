{ inputs, ... }:
{
  flake-file.inputs = {
    hyprcap = {
      url = "github:alonso-herreros/hyprcap";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  dotfiles-modules.hyprcap = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {

        home.packages = with pkgs; [
          inputs.hyprcap.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      };
  };
}
