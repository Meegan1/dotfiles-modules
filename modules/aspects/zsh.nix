{
  dotfiles-modules.zsh = {
    homeManager =
      {
        config,
        lib,
        ...
      }:
      {
        programs.zsh = {
          enable = true;
          dotDir = "${config.home.homeDirectory}/.config/zsh";
          shellAliases = {
            nix = lib.mkDefault "noglob nix";
            garbage-collect = lib.mkDefault "noglob nix-collect-garbage -d";
            update = lib.mkDefault "noglob nix flake update --flake ~/dotfiles";
          };
          enableCompletion = false;
          antidote = {
            enable = true;
            plugins = [
              "belak/zsh-utils path:completion"

              "zsh-users/zsh-syntax-highlighting"
              "zsh-users/zsh-autosuggestions"

              "ohmyzsh/ohmyzsh path:lib"
              "ohmyzsh/ohmyzsh path:plugins/git"
              "ohmyzsh/ohmyzsh path:plugins/pip"
              "ohmyzsh/ohmyzsh path:plugins/command-not-found"
              "ohmyzsh/ohmyzsh path:plugins/kubectl"
              "ohmyzsh/ohmyzsh path:plugins/colorize"
            ];
          };

          # bind Ctrl+Y to accept the autosuggestion
          initContent = lib.mkMerge [
            # oh-my-zsh pieces bundled via antidote read $ZSH_CACHE_DIR, which
            # oh-my-zsh.sh would normally set; without it the kubectl plugin's
            # completion generator writes to /completions and aborts the shell.
            # Must run before the antidote block, hence mkBefore.
            (lib.mkBefore ''
              export ZSH_CACHE_DIR="''${ZSH_CACHE_DIR:-''${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh}"
              mkdir -p "$ZSH_CACHE_DIR/completions"
            '')
            ''
            # accept the current zsh-autosuggestions suggestion with Ctrl+Y
            bindkey '^Y' autosuggest-accept

            autoload -U history-search-end
            zle -N history-beginning-search-backward-end history-search-end
            zle -N history-beginning-search-forward-end history-search-end

            # jump to previous history entry that begins with the current buffer (Ctrl+P)
            bindkey '^P' history-beginning-search-backward-end
            bindkey '^N' history-beginning-search-forward-end

            # clear autosuggestion when using history search
            ZSH_AUTOSUGGEST_CLEAR_WIDGETS+=(history-beginning-search-backward-end history-beginning-search-forward-end)
            ''
          ];
        };
      };
  };
}
