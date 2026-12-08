{ dotfiles-modules.hammerspoon = {
    # not packaged in nixpkgs — install via homebrew
    darwin.homebrew.casks = [ "hammerspoon" ];

    homeManager =
      { pkgs, lib, ... }:
      {
        # cmd+drag to move / cmd+right-drag to resize (see the file header)
        home.file.".hammerspoon/init.lua".source = ./config/init.lua;

        # `hs` on PATH for remote debugging of the running instance
        home.packages = [
          (pkgs.writeShellScriptBin "hs" ''
            exec /Applications/Hammerspoon.app/Contents/Frameworks/hs/hs "$@"
          '')
        ];

        # the config is a nix-store symlink, which FSEvents doesn't notice,
        # so restart Hammerspoon on every activation to pick up changes
        home.activation.restartHammerspoon =
          lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            /usr/bin/killall Hammerspoon 2> /dev/null || true
            /usr/bin/open -ga Hammerspoon
          '';

        launchd.agents.hammerspoon = {
          enable = true;
          config = {
            ProgramArguments = [
              "/usr/bin/open"
              "-ga"
              "Hammerspoon"
            ];
            RunAtLoad = true;
            KeepAlive = false;
          };
        };
      };
  };
}
