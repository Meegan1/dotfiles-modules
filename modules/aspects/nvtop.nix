{
  dotfiles-modules.nvtop = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          nvtop
        ];
      };
  };
}
