{
  dotfiles-modules.ollama = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          (ollama.override (
            pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux { acceleration = "cuda"; }
          ))
        ];
      };
  };
}
