{
  dotfiles-modules.sioyek = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          sioyek
        ];
      };
  };
}
