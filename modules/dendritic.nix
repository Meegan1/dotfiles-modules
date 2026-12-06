{ inputs, lib, ... }:
{
  imports = [
    (inputs.flake-file.flakeModules.dendritic or { })
    (inputs.den.flakeModules.dendritic or { })
  ];

  flake-file.inputs = {
    den.url = lib.mkDefault "github:denful/den";
    # mkForce: flake-file's own dendritic module defaults this to vic; our
    # consumers (and the check below) expect the denful fork.
    flake-file.url = lib.mkForce "github:denful/flake-file";
    home-manager = {
      url = lib.mkDefault "github:nix-community/home-manager";
      inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";
    };
  };
}
