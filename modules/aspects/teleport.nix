{
  dotfiles-modules.teleport = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          teleport
        ];
      };
  };
}
