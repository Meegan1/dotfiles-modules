{ inputs, ... }:
{
  flake-file.inputs = {
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.6.0";
  };

  dotfiles-modules.flatpak = {

    nixos = {
      services.flatpak.enable = true;
    };

    homeManager =
      {
        config,
        ...
      }:
      {
        imports = [
          inputs.nix-flatpak.homeManagerModules.nix-flatpak
        ];

        services.flatpak.remotes = [
          {
            name = "flathub";
            location = "https://flathub.org/repo/flathub.flatpakrepo";
          }
          {
            name = "flathub-beta";
            location = "https://flathub.org/beta-repo/flathub-beta.flatpakrepo";
          }
        ];

        xdg.systemDirs = {
          data = [
            "/var/lib/flatpak/exports/share"
            "${config.home.homeDirectory}/.local/share/flatpak/exports/share"
          ];
        };
      };
  };
}
