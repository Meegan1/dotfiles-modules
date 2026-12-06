{
  dotfiles-modules.uv = {
    homeManager =
      {
        pkgs,
        config,
        ...
      }:
      {
        home.packages = with pkgs; [
          uv
        ];

        # Add bin to PATH
        home.sessionPath = [
          "${config.home.homeDirectory}/.local/bin"
        ];
      };
  };
}
