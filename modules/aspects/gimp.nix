{
  dotfiles-modules.gimp = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          gimp
        ];
      };
  };
}
