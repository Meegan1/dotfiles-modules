{
  dotfiles-modules.fastfetch = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          fastfetch
        ];
      };
  };
}
