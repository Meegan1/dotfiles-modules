{ inputs, ... }:
let
  # Shared between the NixOS and nix-darwin sections; only the imported
  # module differs. Both wire the stylix Home Manager module into
  # home-manager users, which aspects like gtk rely on.
  stylixModule =
    module:
    {
      pkgs,
      ...
    }:
    {
      imports = [
        module
      ];

      stylix = {
        enable = true;
        autoEnable = false;

        polarity = "dark";

        base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-macchiato.yaml";

        # Stylix master still declares release = "26.11" while we run
        # nixpkgs 27.05; drop this once stylix ships 27.05 support.
        enableReleaseChecks = false;
      };
    };
in
{
  flake-file.inputs = {
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  dotfiles-modules.stylix = {
    nixos = stylixModule inputs.stylix.nixosModules.stylix;
    darwin = stylixModule inputs.stylix.darwinModules.stylix;
  };
}
