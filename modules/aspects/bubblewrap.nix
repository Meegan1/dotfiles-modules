{
  dotfiles-modules.bubblewrap = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          bubblewrap
        ];
      };
  };
}
