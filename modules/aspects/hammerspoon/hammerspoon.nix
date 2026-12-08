{ dotfiles-modules.hammerspoon = {
    # not packaged in nixpkgs — install via homebrew
    darwin.homebrew.casks = [ "hammerspoon" ];

    homeManager =
      { pkgs, ... }:
      {
        # cmd+drag to move / cmd+right-drag to resize (see the file header)
        home.file.".hammerspoon/init.lua".source = ./config/init.lua;

        # `hs` on PATH for remote debugging of the running instance
        home.packages = [
          (pkgs.writeShellScriptBin "hs" ''
            exec /Applications/Hammerspoon.app/Contents/Frameworks/hs/hs "$@"
          '')
        ];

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
