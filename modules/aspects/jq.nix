{
  dotfiles-modules.jq = {
    homeManager = {
      programs.jq = {
        enable = true;
      };
    };
  };
}
