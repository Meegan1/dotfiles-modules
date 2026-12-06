{
  dotfiles-modules.starship = {
    homeManager = {
      programs.starship = {
        enable = true;
        enableZshIntegration = true;

        settings = {
          format = "$directory$git_branch$git_state$git_status$kubernetes\n$character";
          kubernetes.disabled = false;
          kubernetes.format = "[$symbol $context(\($namespace\))]($style) ";
        };
      };
    };
  };
}
