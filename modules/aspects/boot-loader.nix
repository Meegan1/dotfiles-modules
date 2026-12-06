{ inputs, ... }:
{
  flake-file.inputs = {
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
      # lanzaboote pins a rust-overlay that still uses the deprecated
      # stdenv.is* accessors; share one up-to-date instance instead.
      inputs.rust-overlay.follows = "rust-overlay";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  dotfiles-modules.boot-loader = {

    nixos =
      {
        pkgs,
        lib,
        ...
      }:
      {
        imports = [
          inputs.lanzaboote.nixosModules.lanzaboote
        ];

        boot.loader = {
          efi.canTouchEfiVariables = true;
          efi.efiSysMountPoint = "/boot";
          systemd-boot = {
            enable = lib.mkForce false;
            editor = false;
          };

          # Hide the OS choice for bootloaders.
          # It's still possible to open the bootloader list by pressing any key
          # It will just not appear on screen unless a key is pressed
          timeout = 0;
        };

        boot.plymouth = {
          enable = true;
          theme = lib.mkDefault "owl";
          themePackages = with pkgs; [
            # By default we would install all themes
            (adi1090x-plymouth-themes.override {
              selected_themes = [ "owl" ];
            })
          ];
        };

        boot = {
          # Enable "Silent boot"
          consoleLogLevel = 3;
          kernelParams = [
            "quiet"
            "splash"
            "udev.log_priority=3"
            "rd.systemd.show_status=auto"
          ];
        };

        boot.lanzaboote = {
          enable = true;
          pkiBundle = "/var/lib/sbctl";
        };

      };
  };
}
