{
  dotfiles-modules.udisks2 = {
    nixos = {
      services.udisks2 = {
        enable = true;
      };
    };
  };
}
