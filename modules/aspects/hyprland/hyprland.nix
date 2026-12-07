{
  den,
  dotfiles-modules,
  lib,
  inputs,
  ...
}:
{
  flake-file.inputs = {
    hyprland.url = "github:hyprwm/hyprland";
    hyprland.inputs.nixpkgs.follows = "nixpkgs";
  };

  dotfiles-modules.hyprland = {
    includes = [
      dotfiles-modules.tmux
      dotfiles-modules.git
      dotfiles-modules.meegbar
      dotfiles-modules.nautilus
      dotfiles-modules.fonts
      dotfiles-modules.pavucontrol
      dotfiles-modules.wlogout
      dotfiles-modules.vicinae
      dotfiles-modules.stylix
      dotfiles-modules.cursor
      dotfiles-modules.qt
      dotfiles-modules.gtk
      dotfiles-modules.hyprcap
    ];

    nixos =
      { pkgs, ... }:
      {
        nix.settings = {
          substituters = [ "https://hyprland.cachix.org" ];
          trusted-substituters = [ "https://hyprland.cachix.org" ];
          trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
        };
        xdg.portal = {
          enable = true;
          xdgOpenUsePortal = true;

          # Important on Hyprland: include both
          extraPortals = [
            inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland
            pkgs.xdg-desktop-portal-gtk
          ];

          # Force interface routing so screenshot goes to Hyprland backend
          config = {
            common = {
              default = [
                "hyprland"
                "gtk"
              ];
              "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
              "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
              "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
            };
          };
        };

        programs.hyprland = {
          enable = true;
          package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
          portalPackage =
            inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
          xwayland = {
            enable = true;
          };

          withUWSM = true;
        };
      };

    homeManager =
      {
        pkgs,
        lib,
        ...
      }:
      {
        home.file = {
          ".config/hypr" = lib.mkDefault {
            source = ./config;
            recursive = true;
          };
          ".config/hypr/xdph.conf".text = lib.hm.generators.toHyprconf {
            attrs = {
              screencopy = {
                allow_token_by_default = true;
              };
            };
          };
        };

        home.packages =
          with pkgs;
          lib.optionals stdenv.hostPlatform.isLinux [
            wl-clipboard
            hyprshot
          ];

        services.hyprpolkitagent.enable = true;

        programs.hyprlock.enable = true;

        services.hyprpaper.enable = true;

        services.xembed-sni-proxy.enable = true;
      };
  };
}
