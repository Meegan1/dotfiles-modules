{
  dotfiles-modules.kubernetes = {
    homeManager =
      { pkgs, ... }:
      let
        catppuccinTheme = pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/catppuccin/k9s/fdbec82284744a1fc2eb3e2d24cb92ef87ffb8b4/dist/catppuccin-mocha-transparent.yaml";
          hash = "sha256-ZPf7GVnbVOOsoB/wVevxFDwPayk2xKfMul8HXQVGUeE=";
        };
      in
      {
        home.packages = with pkgs; [
          kubeaudit
          kubectl
          kubectl-cnpg
          kustomize
          kubernetes-helm
          helmfile
          fluxcd
          hubble
          kind
          vcluster
          velero
          cilium-cli
        ];

        # Add kubectl alias
        programs.zsh.shellAliases = {
          k = "kubectl";
        };

        programs.k9s = {
          enable = true;
          settings = {
            k9s = {
              ui.skin = "catppuccin-mocha";
            };
          };
          skins.catppuccin-mocha = catppuccinTheme;
        };
      };
  };
}
