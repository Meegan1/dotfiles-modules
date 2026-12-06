{
  dotfiles-modules.gvfs = {
    nixos = {
      services.gvfs = {
        enable = true;
      };
    };
  };
}
