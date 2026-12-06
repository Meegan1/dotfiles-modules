{
  dotfiles-modules.heroic-launcher = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          heroic
        ];
      };
  };
}
