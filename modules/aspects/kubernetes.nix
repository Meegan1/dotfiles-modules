{
  dotfiles-modules.kubernetes = {
    homeManager =
      { pkgs, ... }:
      let
        catppuccin-k9s = pkgs.stdenv.mkDerivation {
          name = "catppuccin-k9s-skins";
          src = builtins.fetchTarball {
            url = "https://github.com/catppuccin/k9s/archive/main.tar.gz";
            sha256 = "0cs7j1z0xq66w0700qcrc6ynzmw3bdr422p1rnkl7hxq8g4a67zn"; # Replace with actual sha256
          };
          installPhase = ''
            mkdir -p $out
            cp -r dist/* $out/
          '';
        };
      in
      {
        home.packages = with pkgs; [
          kubectl
          kubectl-cnpg
          kustomize
          kubernetes-helm
          helmfile
          k9s
          fluxcd
        ];

        # Add kubectl alias
        programs.zsh.shellAliases = {
          k = "kubectl";
        };

        # Set k9s theme to catppuccin
        home.file.".config/k9s/skins".source = "${catppuccin-k9s}";
        home.file.".config/k9s/config.yaml".text = ''
          k9s:
            ui:
              skin: catppuccin-mocha-transparent
        '';
      };
  };
}
