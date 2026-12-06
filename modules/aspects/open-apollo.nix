{ inputs, ... }:
{
  flake-file.inputs.open-apollo = {
    url = "github:rolotrealanis98/open-apollo/v2.1.0";
    flake = false;
  };

  dotfiles-modules.open-apollo = {
    nixos =
      { config, pkgs, lib, ... }:
      let
        oa-src = inputs.open-apollo;
        version = "2.1.0";

        ua-apollo-module = config.boot.kernelPackages.callPackage (
          {
            lib,
            stdenv,
            kernel,
            kernelModuleMakeFlags,
          }:
          stdenv.mkDerivation {
            pname = "ua-apollo";
            inherit version;
            src = oa-src + "/driver";
            nativeBuildInputs = kernel.moduleBuildDependencies;
            buildPhase = ''
              make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build M=$PWD modules ${
                lib.concatMapStringsSep " " (f: "'${f}'") kernelModuleMakeFlags
              }
            '';
            installPhase = ''
              make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build M=$PWD ${
                lib.concatMapStringsSep " " (f: "'${f}'") kernelModuleMakeFlags
              } INSTALL_MOD_PATH=$out modules_install
            '';
            meta = with lib; {
              description = "Open Apollo Linux driver for Universal Audio Apollo interfaces";
              license = licenses.gpl2Only;
              platforms = platforms.linux;
            };
          }
        ) { };

        open-apollo-console = pkgs.rustPlatform.buildRustPackage {
          pname = "open-apollo-console";
          inherit version;
          src = oa-src + "/console-rs";
          cargoLock.lockFile = "${oa-src}/console-rs/Cargo.lock";
          cargoBuildFlags = [
            "-p"
            "oa-assets"
            "-p"
            "uaconsole"
          ];
          doCheck = false;
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postInstall = ''
            wrapProgram $out/bin/uaconsole --prefix LD_LIBRARY_PATH : ${
              lib.makeLibraryPath [
                pkgs.wayland
                pkgs.libxkbcommon
                pkgs.libGL
                pkgs.vulkan-loader
              ]
            }
          '';
          meta.license = lib.licenses.gpl2Only;
        };

        panelsVersion = "2026.10.20";

        open-apollo-panels = pkgs.stdenvNoCC.mkDerivation {
          pname = "open-apollo-plugin-specs";
          inherit version;
          src = pkgs.fetchurl {
            url = "https://github.com/rolotrealanis98/open-apollo-panels/releases/download/v${panelsVersion}/open-apollo-panels-${panelsVersion}.tar.gz";
            sha256 = "sha256-EPJLHbQxUc4q2QZsiHRma+XI6U3WQoXjHjyYORB6w9A=";
          };
          sourceRoot = "open-apollo-panels-${panelsVersion}";
          dontBuild = true;
          installPhase = ''
            mkdir -p $out/share/open-apollo/plugin-specs
            cp specs/PluginSpec_*.json VERSION LICENSE NOTICE.md README.md $out/share/open-apollo/plugin-specs/
          '';
        };

        open-apollo-runtime = pkgs.stdenvNoCC.mkDerivation {
          pname = "open-apollo-mixer-engine";
          inherit version;
          src = oa-src;
          dontBuild = true;
          installPhase = ''
            mkdir -p $out/share/open-apollo
            cp -r $src/mixer-engine $out/share/open-apollo/
            cp -r $src/devices $out/share/open-apollo/
            chmod -R u+w $out/share/open-apollo
            mkdir -p $out/share/open-apollo/tools
            install $src/tools/gen-device-map.py $out/share/open-apollo/tools/
            mkdir -p $out/share/open-apollo/mixer-engine/state
            rm -rf $out/share/open-apollo/mixer-engine/tests
            echo ${version} > $out/share/open-apollo/mixer-engine/.oa-version
          '';
        };

        oa-python = pkgs.python3.withPackages (
          ps: with ps; [
            websockets
            zeroconf
            pyusb
          ]
        );

        apollo-setup-io = pkgs.writeShellScriptBin "apollo-setup-io" ''
          export PATH=${
            lib.makeBinPath [
              pkgs.pipewire
              pkgs.wireplumber
              pkgs.coreutils
              pkgs.gnugrep
              pkgs.gnused
              pkgs.gawk
              pkgs.python3
            ]
          }:$PATH
          exec ${pkgs.bash}/bin/bash ${oa-src}/configs/pipewire/setup-apollo-io.sh "$@"
        '';

        oa-sync = pkgs.writeShellScriptBin "open-apollo-sync-runtime" ''
          set -euo pipefail
          SRC=${open-apollo-runtime}/share/open-apollo
          STATE="''${XDG_STATE_HOME:-$HOME/.local/state}/open-apollo"
          DATA="''${XDG_DATA_HOME:-$HOME/.local/share}/open-apollo"

          VER=$(cat "$SRC/mixer-engine/.oa-version")
          if [ ! -f "$STATE/mixer-engine/.oa-version" ] || [ "$(cat "$STATE/mixer-engine/.oa-version" 2>/dev/null)" != "$VER" ]; then
            mkdir -p "$STATE"
            cp -r "$SRC"/. "$STATE"/
          fi
          chmod -R u+rwX "$STATE"

          SPEC_VER=$(cat ${open-apollo-panels}/share/open-apollo/plugin-specs/VERSION)
          if [ ! -f "$DATA/plugin-specs/VERSION" ] || [ "$(cat "$DATA/plugin-specs/VERSION" 2>/dev/null)" != "$SPEC_VER" ]; then
            rm -rf "$DATA/plugin-specs"
            mkdir -p "$DATA"
            cp -r ${open-apollo-panels}/share/open-apollo/plugin-specs "$DATA/plugin-specs"
          fi
        '';

        oa-worker = pkgs.runCommand "open-apollo-setup-worker" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
          install -Dm755 ${oa-src}/configs/udev/open-apollo-setup-worker $out/bin/open-apollo-setup-worker
          patchShebangs $out/bin/open-apollo-setup-worker
          substituteInPlace $out/bin/open-apollo-setup-worker \
            --replace-fail /usr/local/bin/apollo-setup-io ${apollo-setup-io}/bin/apollo-setup-io
          wrapProgram $out/bin/open-apollo-setup-worker --prefix PATH : ${
            lib.makeBinPath [
              pkgs.pipewire
              pkgs.wireplumber
              pkgs.coreutils
              pkgs.gnugrep
              pkgs.gnused
              pkgs.gawk
              pkgs.util-linux
              pkgs.systemd
              pkgs.sudo
              pkgs.python3
            ]
          }
        '';

        oa-udev = pkgs.runCommand "open-apollo-udev-rules" { } ''
          mkdir -p $out/lib/udev/rules.d $out/lib/udev
          install -Dm644 ${oa-src}/configs/udev/70-ua-apollo-access.rules $out/lib/udev/rules.d/70-ua-apollo-access.rules
          install -Dm644 ${oa-src}/configs/udev/60-thunderbolt-no-rtd3.rules $out/lib/udev/rules.d/60-thunderbolt-no-rtd3.rules
          substitute ${oa-src}/configs/udev/91-ua-apollo.rules $out/lib/udev/rules.d/91-ua-apollo.rules \
            --replace-fail /usr/local/bin/open-apollo-profile-setup $out/lib/udev/open-apollo-profile-setup
          substitute ${oa-src}/configs/udev/open-apollo-profile-setup $out/lib/udev/open-apollo-profile-setup \
            --replace-fail /usr/local/bin/open-apollo-setup-worker ${oa-worker}/bin/open-apollo-setup-worker
          chmod +x $out/lib/udev/open-apollo-profile-setup
        '';

        open-apollo-extract-firmware = pkgs.writeShellScriptBin "open-apollo-extract-firmware" ''
          if [ $# -eq 0 ]; then
            echo "usage: sudo open-apollo-extract-firmware [--accept-unknown] /path/to/windows-C" >&2
            exit 2
          fi
          from=()
          extra=()
          for arg in "$@"; do
            case "$arg" in
              -*) extra+=("$arg") ;;
              *) from+=("--from" "$arg") ;;
            esac
          done
          mkdir -p /var/lib/ua-apollo/firmware/universal-audio
          exec ${open-apollo-console}/bin/oa-assets firmware \
            --out /var/lib/ua-apollo/firmware/universal-audio \
            "''${extra[@]}" "''${from[@]}"
        '';
      in
      {
        boot.extraModulePackages = [ ua-apollo-module ];
        boot.kernelParams = [
          "iommu=pt"
          "firmware_class.path=/var/lib/ua-apollo/firmware"
        ];

        services.udev.packages = [ oa-udev ];

        environment.etc."wireplumber/wireplumber.conf.d/51-ua-apollo.conf".source =
          "${oa-src}/configs/wireplumber/51-ua-apollo.conf";

        environment.systemPackages = with pkgs; [
          open-apollo-console
          apollo-setup-io
          open-apollo-extract-firmware
          oa-sync
          (makeDesktopItem {
            name = "open-apollo-console";
            desktopName = "Open Apollo Console";
            exec = "${open-apollo-console}/bin/uaconsole --writes";
            icon = "audio-card";
            categories = [
              "AudioVideo"
              "Audio"
            ];
            terminal = false;
          })
        ];

        systemd.user.services.ua-mixer-daemon = {
          description = "Open Apollo mixer daemon";
          after = [
            "pipewire.service"
            "wireplumber.service"
          ];
          wants = [ "pipewire.service" ];
          serviceConfig = {
            Type = "simple";
            ExecStartPre = "${oa-sync}/bin/open-apollo-sync-runtime";
            ExecStart = "${oa-python}/bin/python3 %S/open-apollo/mixer-engine/ua_mixer_daemon.py";
            Restart = "on-failure";
            RestartSec = "5";
          };
          wantedBy = [ "default.target" ];
        };
      };
  };
}
