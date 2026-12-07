{ inputs, lib, ... }:
{
  flake-file.inputs.sops-nix.url = lib.mkDefault "github:Mic92/sops-nix";
  flake-file.inputs.sops-nix.inputs.nixpkgs.follows = lib.mkDefault "nixpkgs";

  dotfiles-modules.sops-nix = {
    nixos =
      { pkgs, ... }:
      {
        imports = [
          inputs.sops-nix.nixosModules.sops
        ];

        environment.systemPackages = with pkgs; [
          age
          sops
        ];

        sops.age.keyFile = "/var/lib/sops-nix/key.txt";
        sops.age.generateKey = false;
        sops.age.plugins = [
          pkgs.age-plugin-yubikey
        ];
      };

    darwin =
      { pkgs, ... }:
      {
        imports = [
          inputs.sops-nix.darwinModules.sops
        ];

        environment.systemPackages = with pkgs; [
          age
          sops
        ];
      };
  };
}
