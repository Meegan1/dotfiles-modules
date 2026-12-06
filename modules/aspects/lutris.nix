{ den, ... }:
{
  dotfiles-modules.lutris = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          (lutris.override {
            extraLibraries = pkgs: [ ];
          })
          # Icon themes
          adwaita-icon-theme
          gnutls
        ];
      };
  };
}
