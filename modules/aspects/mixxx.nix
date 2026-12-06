{
  dotfiles-modules.mixxx = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          mixxx
        ];
      };
  };
}
