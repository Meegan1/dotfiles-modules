{
  dotfiles-modules.studio-one = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = [
          (pkgs.callPackage ./_package.nix { })
        ];
      };
  };
}
