{
  dotfiles-modules.nix-ld = {
    nixos =
      { pkgs, ... }:
      let
        # Runtime libs for prebuilt GTK apps, which link against GTK3 +
        # WebKitGTK 4.1. Rather than enumerating the ~100 transitive libraries
        # by hand, build one lib/ symlink farm from the full runtime closure
        # of webkitgtk_4_1, computed at build time — so it keeps working when
        # webkitgtk and friends update.
        gtkWebkitLibs = pkgs.runCommand "nix-ld-gtk-webkit-libs"
          {
            # declaring webkitgtk here mounts its full runtime closure in the
            # (sandboxed) build environment, which the loop below walks
            rootPackage = pkgs.webkitgtk_4_1;
          }
          ''
            shopt -s nullglob
            mkdir -p $out/lib
            while read -r p; do
              if [ -d "$p/lib" ]; then
                for f in "$p/lib"/*; do
                  ln -sfn "$f" "$out/lib/$(basename "$f")"
                done
              fi
            done < ${pkgs.closureInfo { rootPaths = [ pkgs.webkitgtk_4_1 ]; }}/store-paths
          '';
      in
      {
        programs.nix-ld.enable = true;
        programs.nix-ld.libraries = with pkgs; [
          gtkWebkitLibs
          acl
          attr
          bzip2
          dbus
          expat
          fontconfig
          freetype
          fuse3
          icu
          libnotify
          libsodium
          libssh
          libunwind
          libusb1
          libuuid
          nspr
          nss
          stdenv.cc.cc
          util-linux
          zlib
          zstd
        ];
      };
  };
}
