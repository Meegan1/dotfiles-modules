{
  dotfiles-modules.nodejs = {
    homeManager =
      {
        config,
        pkgs,
        ...
      }:
      {
        home.packages =
          with pkgs;
          [
            nodejs_22
            yarn
            pnpm
            fnm
          ];

        home.sessionPath = [
          "${config.home.homeDirectory}/.npm-packages/bin"
        ];
      };
  };
}
