{
  dotfiles-modules.pavucontrol = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          pavucontrol
        ];
      };
  };
}
