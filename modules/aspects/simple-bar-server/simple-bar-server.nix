{
  dotfiles-modules.simple-bar-server = {
    homeManager =
      {
        lib,
        pkgs,
        ...
      }:
      {
        # Runs the websocket bridge simple-bar talks to when enableServer /
        # aerospaceServerRefresh are on in .simplebarrc (see the ubersicht
        # aspect). AeroSpace hooks curl its http realm on port 7776.
        launchd.agents.simple-bar-server = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          enable = true;
          config = {
            ProgramArguments = [
              "${pkgs.callPackage ./_package.nix { }}/bin/simple-bar-server"
            ];
            KeepAlive = true;
            RunAtLoad = true;
          };
        };
      };
  };
}
