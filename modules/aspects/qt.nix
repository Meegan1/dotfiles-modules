{
  dotfiles-modules.qt = {
    homeManager = {
      qt = {
        enable = true;
      };

      # https://github.com/nix-community/stylix/issues/2183
      stylix.targets.qt = {
        enable = true;
      };
    };
  };
}
