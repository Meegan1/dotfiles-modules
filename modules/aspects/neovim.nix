{ inputs, lib, ... }:
{
  flake-file.inputs.nvim-flake.url = lib.mkDefault "github:meegan1/nvim-flake";

  dotfiles-modules.neovim = {
    nixos = {
      # Set default editor to nvim
      environment.variables.EDITOR = "nvim";
    };

    homeManager =
      { config, ... }:
      {
        imports = [ inputs.nvim-flake.homeModules.default ];

        nvim.enable = true;

        home.sessionVariables = {
          ZK_NOTEBOOK_DIR = "${config.home.homeDirectory}/notes";
        };
      };
  };
}
