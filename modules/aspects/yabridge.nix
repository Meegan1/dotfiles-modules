{
  dotfiles-modules.yabridge.homeManager =
    { pkgs, lib, ... }:
    let
      yabridge-master-rev = "7529c2d67330f7507649e903ce90782b58153a95";

      asio = pkgs.fetchFromGitHub {
        owner = "chriskohlhoff";
        repo = "asio";
        rev = "ed6aa8a13d51dfc6c00ae453fc9fb7df5d6ea963";
        hash = "sha256-B9tFXcmBn7n4wEdnfjw5o90fC/cG5+WMdu/K4T6Y+jI=";
      };

      yabridge-src = pkgs.fetchFromGitHub {
        owner = "robbert-vdh";
        repo = "yabridge";
        rev = yabridge-master-rev;
        hash = "sha256-uJ3fLmmp1X4jUmNkYUWpS5jhNxJZLJsFMWXd918XHTY=";
      };

      wine-wow64 = pkgs.wineWow64Packages // {
        yabridge = pkgs.wineWow64Packages.stable;
      };

      yabridge-master =
        (pkgs.yabridge.override {
          wineWow64Packages = wine-wow64;
        }).overrideAttrs (old: {
          src = yabridge-src;
          patches =
            builtins.filter (
              p: !(lib.hasSuffix "libyabridge-drop-32-bit-support.patch" (toString p))
            ) old.patches
            ++ [ ./yabridge-editor-position.patch ];
          postUnpack = old.postUnpack + ''
            rm -rf "$sourceRoot/subprojects/asio"
            cp -R --no-preserve=mode,ownership ${asio} "$sourceRoot/subprojects/asio"
          '';
        });

      yabridgectl-master =
        (pkgs.yabridgectl.override {
          yabridge = yabridge-master;
          wineWow64Packages = wine-wow64;
        }).overrideAttrs (old: {
          src = yabridge-src;
          sourceRoot = yabridge-src.name;
          patchFlags = [ "-p1" ];
          cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
            name = "yabridgectl-master-cargo-vendor";
            src = yabridge-src;
            sourceRoot = yabridge-src.name;
            hash = "sha256-WQ90IAyoUEDRf/N3XQPSSwZ/Lrtne1Tk6otFPKpA7Ik=";
          };
        });

      yabridge-wrapped = pkgs.symlinkJoin {
        name = "yabridge-wrapped";
        paths = [
          yabridge-master
        ];
        buildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/yabridge-host.exe \
            --run 'export WINEPREFIX="$HOME/music/wine"'
        '';
      };
    in
    {
      home.packages = [
        yabridge-wrapped
        yabridgectl-master
      ];
    };
}
