{
  # This module adds an `open` package to the environment, which uses `xdg-open` to open files and URLs with the default applications.
  dotfiles-modules.open = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          (pkgs.writeShellScriptBin "open" ''
            xdg-open "$@" &>/dev/null & disown
          '')
        ];

        programs.zsh.initContent = ''
          compdef '_files' open
        '';
      };
  };
}
