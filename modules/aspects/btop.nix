{
  dotfiles-modules.btop = {
    homeManager =
      { pkgs, ... }:
      {
        programs.btop = {
          enable = true;
          # NVIDIA GPU monitoring on linux
          package = pkgs.btop.override (
            pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux { cudaSupport = true; }
          );

          settings = {
            vim_keys = true;
          };
        };
      };
  };
}
