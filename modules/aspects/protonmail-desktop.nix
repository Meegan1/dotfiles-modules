{
  dotfiles-modules.protonmail-desktop = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          protonmail-desktop
        ];
      };
  };
}
