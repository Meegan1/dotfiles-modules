{
  dotfiles-modules.firejail = {
    nixos = {
      programs.firejail = {
        enable = true;
      };
    };
  };
}
