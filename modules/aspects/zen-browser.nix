{ inputs, ... }:
{
  flake-file.inputs = {
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  dotfiles-modules.zen-browser = {
    homeManager =
      {
        pkgs,
        lib,
        ...
      }:
      {
        imports = [
          inputs.zen-browser.homeModules.beta
        ];

        home.packages = [
          (pkgs.writeShellScriptBin "zen-trust-devenv-cert" ''
            set -euo pipefail
            ${pkgs.nssTools}/bin/certutil -A \
              -n "devenv-mkcert-$(basename "$PWD")" \
              -t "C,," \
              -i .devenv/state/mkcert/rootCA.pem \
              -d "sql:$HOME/.config/zen/default"
          '')
          (pkgs.writeShellScriptBin "zen-untrust-devenv-cert" ''
            set -euo pipefail
            ${pkgs.nssTools}/bin/certutil -D \
              -n "devenv-mkcert-$(basename "$PWD")" \
              -d "sql:$HOME/.config/zen/default"
          '')
        ];

        programs.zen-browser = {
          enable = true;
          setAsDefaultBrowser = true;

          policies =
            let
              mkPluginUrl = id: "https://addons.mozilla.org/firefox/downloads/latest/${id}/latest.xpi";

              mkExtensionEntry =
                {
                  id,
                  pinned ? false,
                }:
                let
                  base = {
                    install_url = mkPluginUrl id;
                    installation_mode = "force_installed";
                  };
                in
                if pinned then base // { default_area = "navbar"; } else base;

              mkExtensionSettings = builtins.mapAttrs (
                _: entry: if builtins.isAttrs entry then entry else mkExtensionEntry { id = entry; }
              );
            in
            {
              DisableAppUpdate = true;
              DisableTelemetry = true;
              DisablePocket = true;
              OfferToSaveLogins = false;
              AutofillAddressEnabled = false;
              AutofillCreditCardEnabled = false;
              DontCheckDefaultBrowser = true;

              ExtensionSettings = mkExtensionSettings {
                "uBlock0@raymondhill.net" = mkExtensionEntry {
                  id = "ublock-origin";
                  pinned = true;
                };
                "{d634138d-c276-4fc8-924b-40a0ea21d284}" = mkExtensionEntry {
                  id = "1password-x-password-manager";
                  pinned = true;
                };
              };

              SecurityDevices = {
                "System Trust" = "${pkgs.p11-kit}/lib/pkcs11/p11-kit-trust.so";
              };
            };

          profiles.default = {
            keyboardShortcuts = [
              {
                id = "key_newNavigator";
                key = "n";
                modifiers = {
                  control = true;
                };
              }
              {
                id = "key_privatebrowsing";
                key = "n";
                modifiers = {
                  control = true;
                  shift = true;
                };
              }
            ];

            search = {
              force = true;
              default = "kagi";
              engines = {
                kagi = {
                  name = "Kagi";
                  urls = [
                    {
                      template = "https://kagi.com/search?q={searchTerms}";
                    }
                  ];
                  definedAliases = [ "@kagi" ];
                };
              };
            };
          };
        };

        # mime associations are a freedesktop concept; on darwin the browser
        # registers itself with Launch Services instead.
        xdg.mimeApps = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          enable = true;
          defaultApplications = {
            "text/html" = "zen-beta.desktop";
            "x-scheme-handler/http" = "zen-beta.desktop";
            "x-scheme-handler/https" = "zen-beta.desktop";
            "x-scheme-handler/mailto" = "zen-beta.desktop";
          };
        };
      };
  };
}
