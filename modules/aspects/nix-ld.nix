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

        # Compiled gsettings schemas for GTK3 (org.gtk.*, e.g. FileChooser),
        # which gtk4-era sessions don't put on the schema path — prebuilt
        # GTK3 apps abort without them. org.gnome.* desktop schemas come from
        # the session's existing XDG_DATA_DIRS entries instead.
        gtkSchemas = pkgs.runCommand "nix-ld-gtk3-gsettings-schemas" { } ''
          mkdir -p $out/glib-2.0/schemas
          find ${pkgs.gtk3}/share/gsettings-schemas -name '*.gschema.xml' \
            -exec ln -sf {} $out/glib-2.0/schemas/ \;
          ${pkgs.glib.dev}/bin/glib-compile-schemas $out/glib-2.0/schemas
        '';
      in
      {
        programs.nix-ld.enable = true;
        # glib/gio runtime data the lib farm cannot carry
        environment.sessionVariables.GSETTINGS_SCHEMA_DIR = "${gtkSchemas}/glib-2.0/schemas";
        # TLS support for webkit-based webviews (libsoup looks it up via GIO)
        environment.sessionVariables.GIO_EXTRA_MODULES = [ "${pkgs.glib-networking.out}/lib/gio/modules" ];
        # Prebuilt launchers sometimes exec tools by hardcoded FHS paths
        # (/usr/bin/realpath, /usr/bin/xdg-open, …), which NixOS does not
        # provide. Provide them at boot via tmpfiles symlinks.
        systemd.tmpfiles.rules = [
          "L+ /usr/bin/realpath - - - - /run/current-system/sw/bin/realpath"
          "L+ /usr/bin/xdg-open - - - - /run/current-system/sw/bin/xdg-open"
          "L+ /usr/bin/nvidia-smi - - - - /run/current-system/sw/bin/nvidia-smi"
          "L+ /bin/bash - - - - /run/current-system/sw/bin/bash"
        ];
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
