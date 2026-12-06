{
  dotfiles-modules.teams = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          teams-for-linux
        ];
      };
  };
}
