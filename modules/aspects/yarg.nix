{
  dotfiles-modules.yarg = {
    nixos =
      {
        pkgs,
        ...
      }:
      {
        environment.systemPackages = with pkgs; [
          yarg
        ];
      };
  };
}
