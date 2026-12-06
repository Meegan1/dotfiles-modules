{
  dotfiles-modules.bitwig-studio = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          bitwig-studio
        ];
      };
  };
}
