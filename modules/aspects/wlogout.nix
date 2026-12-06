{
  dotfiles-modules.wlogout = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          wlogout
        ];
      };
  };
}
