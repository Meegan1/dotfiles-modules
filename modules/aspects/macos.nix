{
  dotfiles-modules.macos = {
    darwin =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          # Fix Finder alias resolution for /nix/store paths
          pkgs.mkalias
        ];

        system.defaults = {
          NSGlobalDomain = {
            KeyRepeat = 2;
            InitialKeyRepeat = 15;
            ApplePressAndHoldEnabled = false;
          };
        };

        # homebrew comes via the nix-homebrew aspect
        homebrew.casks = [
          "linearmouse"
          "syntax-highlight"
        ];
      };
  };
}
