{
  dotfiles-modules.hydralauncher = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          hydralauncher
        ];
      };
  };
}
