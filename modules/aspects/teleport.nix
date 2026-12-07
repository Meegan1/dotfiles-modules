{
  dotfiles-modules.teleport = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          teleport
        ];

        # Stop teleport from adding keys to the agent
        home.sessionVariables.TELEPORT_ADD_KEYS_TO_AGENT = "no";
      };
  };
}
