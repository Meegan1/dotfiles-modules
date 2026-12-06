{
  dotfiles-modules.nicotine-plus = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          nicotine-plus
        ];
      };
  };
}
