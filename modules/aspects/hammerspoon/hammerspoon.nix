{ dotfiles-modules.hammerspoon = {
    # not packaged in nixpkgs — install via homebrew
    darwin.homebrew.casks = [ "hammerspoon" ];

    homeManager = {
      # cmd+drag to move / cmd+right-drag to resize (see the file header)
      home.file.".hammerspoon/init.lua".source = ./config/init.lua;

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
