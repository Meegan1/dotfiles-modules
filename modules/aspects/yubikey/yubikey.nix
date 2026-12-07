{
  dotfiles-modules.yubikey = {
    # Linux: PAM u2f for login/sudo/etc. The u2f mappings are a sops secret
    # provided by the host (see sops.secrets."u2f-mappings"); hosts without
    # it still get the tooling but no u2f auth.
    nixos =
      {
        pkgs,
        config,
        lib,
        ...
      }:
      let
        hasMappings = config ? sops.secrets.u2f-mappings;
      in
      {
        environment.systemPackages = with pkgs; [
          yubikey-manager
          age-plugin-yubikey
        ];

        security.pam.u2f.settings = lib.mkIf hasMappings {
          cue = true;
          origin = "pam://yubi";
          authfile = config.sops.secrets.u2f-mappings.path;
        };

        security.pam.services = lib.mkIf hasMappings {
          login.u2fAuth = true;
          sudo.u2fAuth = true;
          greetd.u2fAuth = true;
          polkit-1.u2fAuth = true;

          hyprlock = {
            u2fAuth = true;
            unixAuth = true;
          };
        };

        security.polkit.enable = true;

        services.pcscd.enable = true;
      };

    # https://github.com/gshpychka/dotfiles/blob/main/machines/eve/touch-id.nix
    darwin =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      with lib;
      let
        cfg = config.security.pam;
      in
      {
        options = {
          security.pam.enableSudoYubikey = mkEnableOption ''
            Enable sudo authentication with a YubiKey (pam_u2f).

            Create ~/.config/Yubico/u2f_keys using pamu2fcfg.

          '';
        };

        # Tooling for editing sops secrets addressed to YubiKeys, matching
        # what the nixos section installs.
        config = lib.mkMerge [
          {
            environment.systemPackages = with pkgs; [
              yubikey-manager
              age-plugin-yubikey
            ];
          }
          (lib.mkIf (cfg.enableSudoYubikey) {
            environment.systemPackages = [ pkgs.pam_u2f ];
            environment.etc."pam.d/sudo_local".text = lib.mkOrder 500 ''
              # YubiKey U2F for sudo (user mapping file)
              # "cue" prints a prompt; "nouserok" allows users without u2f_keys to fall back to password
              auth       sufficient     ${pkgs.pam_u2f}/lib/security/pam_u2f.so authfile=.config/Yubico/u2f_keys cue nouserok
            '';
          })
        ];
      };
  };
}
