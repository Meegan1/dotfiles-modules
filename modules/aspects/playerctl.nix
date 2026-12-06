{
  dotfiles-modules.playerctl = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          playerctl
        ];
      };
  };
}
