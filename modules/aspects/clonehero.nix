{
  dotfiles-modules.clonehero = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          clonehero
        ];
      };
  };
}
