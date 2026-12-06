{
  dotfiles-modules.loupe = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          loupe
        ];
      };
  };
}
