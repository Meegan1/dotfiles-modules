{
  pkgs,
  lib,
  stdenv,
  fetchurl,
}:

stdenv.mkDerivation rec {
  pname = "studioone";
  version = "7.0";

  src = fetchurl {
    url = "https://studioone_content.presonusmusic.com/studioone/723RC1SCR1PT/studioone7.flatpak?verify=1766953806-LNqg0UOYmj37VPjnIiiMGV6KPIfucHb9m7LyhEyRPhw%3D";
    sha256 = "sha256-7/JUJdIeQ7x/bl1dtIb3Hp/KwGz9iYdjQ5tokxfujOQ=";
    name = "studioone7.flatpak";
  };

  nativeBuildInputs = [ pkgs.flatpak ];

  dontUnpack = true;
  dontBuild = true;

  installPhase = ''
    mkdir -p $out/share/flatpak
    cp ${src} $out/share/flatpak/studioone7.flatpak

    mkdir -p $out/bin
    cat > $out/bin/studio-one-install <<EOF
    #!/bin/sh
    echo "Installing Studio One 7 Flatpak..."
    ${pkgs.flatpak}/bin/flatpak install --user -y $out/share/flatpak/studioone7.flatpak
    EOF
    chmod +x $out/bin/studio-one-install
  '';

  meta = with lib; {
    description = "Studio One 7 DAW";
    homepage = "https://www.presonus.com/";
    platforms = platforms.linux;
  };
}
