{
  dotfiles-modules.blender = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          blender
        ];
      };
  };
}
