{
  dotfiles-modules.greetd = {
    nixos =
      { pkgs, ... }:
      let
        startHyprland = pkgs.writeShellScriptBin "Hyprland" ''
          clear
          exec uwsm start -e -D Hyprland hyprland.desktop > /dev/null 2>&1
        '';
      in
      {
        services.greetd = {
          enable = true;

          settings = {
            default_session = {
              command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd ${startHyprland}/bin/Hyprland";
              user = "greeter";
            };
          };
        };

        systemd.services.greetd.serviceConfig = {
          Type = "idle";
          StandardInput = "tty";
          StandardOutput = "tty";
          StandardError = "journal"; # Without this errors will spam on screen
          # Without these bootlogs will spam on screen
          TTYReset = true;
          TTYVHangup = true;
          TTYVTDisallocate = true;
        };
      };
  };
}
