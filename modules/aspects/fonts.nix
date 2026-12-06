{
  dotfiles-modules.fonts = {
    homeManager =
      {
        pkgs,
        lib,
        ...
      }:
      {
        home.packages = with pkgs; [
          monaspace
          montserrat
        ]
        # GTK icon theme, linux desktop only.
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ papirus-icon-theme ];

        fonts.fontconfig.enable = true;
      };
  };
}
