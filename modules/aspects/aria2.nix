{
  dotfiles-modules.aria2 = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          aria2
        ];
      };
  };
}
