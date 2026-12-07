{
  dotfiles-modules.dev = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          go
          php
          php83Packages.composer
          openjdk
          python3
          cmake
          ninja
          pkg-config
          autoconf
          automake
          libevent
          lua5_4
          utf8proc
          glib
          gnutls
          gnupg
          gitleaks
          imagemagick
          ghostscript
          # Dropped from the dissolved legacy aspect; carried for parity.
          mariadb.client
          postgresql
          nmap
          semantic-release
        ];
      };
  };
}
