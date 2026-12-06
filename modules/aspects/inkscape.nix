{
  dotfiles-modules.inkscape = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          inkscape
        ];
      };
  };
}
