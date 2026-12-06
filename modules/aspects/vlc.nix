{
  dotfiles-modules.vlc = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          vlc
        ];
      };
  };
}
