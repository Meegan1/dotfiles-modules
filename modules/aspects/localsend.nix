{
  dotfiles-modules.localsend = {
    # The NixOS module opens the firewall and registers the local discovery
    # service; darwin handles that outside nix.
    nixos = {
      programs.localsend.enable = true;
    };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          localsend
        ];
      };
  };
}
