{
  dotfiles-modules.wowup = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          wowup-cf
        ];
      };
  };
}
