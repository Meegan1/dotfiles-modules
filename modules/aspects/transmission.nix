{
  dotfiles-modules.transmission = {
    nixos = {
      services.transmission = {
        enable = true;
      };
    };
  };
}
