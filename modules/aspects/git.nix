{
  dotfiles-modules.git = {
    homeManager = { pkgs, lib, ... }: {
      programs.git = {
        enable = true;
      };

      home.packages = with pkgs; [
        git-wt
        gh
        delta
        git-filter-repo
        lazygit
      ];

      programs.zsh.initContent = (
        lib.mkAfter ''
          eval "$(git wt --init zsh)"
        ''
      );

      programs.git.settings = {
        init = {
          defaultBranch = "main";
        };
        wt = {
          basedir = "../";
        };
      };
    };
  };
}
