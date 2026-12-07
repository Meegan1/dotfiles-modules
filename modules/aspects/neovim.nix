{ inputs, lib, ... }:
{
  flake-file.inputs.nvim-flake.url = lib.mkDefault "github:meegan1/nvim-flake";

  dotfiles-modules.neovim = {
    # Set default editor to nvim on both OS classes
    os.environment.variables.EDITOR = "nvim";

    homeManager =
      { config, ... }:
      {
        imports = [ inputs.nvim-flake.homeModules.default ];

        nvim.enable = true;

        home.sessionVariables = {
          ZK_NOTEBOOK_DIR = "${config.home.homeDirectory}/notes";
          VISUAL = "nvim";
          GIT_EDITOR = "nvim";
        };
      };
  };
}
