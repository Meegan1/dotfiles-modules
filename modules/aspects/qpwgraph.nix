{
  dotfiles-modules.qpwgraph = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          qpwgraph
        ];
      };
  };
}
