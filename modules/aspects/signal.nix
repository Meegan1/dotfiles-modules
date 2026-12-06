{
  dotfiles-modules.signal = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          signal-desktop
        ];
      };
  };
}
