{
  dotfiles-modules.chrome = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          google-chrome
        ];
      };
  };
}
