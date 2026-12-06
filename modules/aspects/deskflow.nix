{
  dotfiles-modules.deskflow = {
    homeManager =
      { pkgs, lib, ... }:
      {
        # darwin installs deskflow via homebrew below
        home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.deskflow
        ];
      };

    darwin = {
      homebrew = {
        taps = [
          "deskflow/homebrew-tap"
        ];

        casks = [
          "deskflow"
        ];
      };
    };
  };
}
