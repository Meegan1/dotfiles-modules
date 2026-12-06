{
  dotfiles-modules.playstation = {
    nixos =
      {
        pkgs,
        ...
      }:
      {
        environment.systemPackages = with pkgs; [
          dualsensectl
        ];

        boot.kernelModules = [
          "hid_sony"
          "hid_playstation"
        ];

        # disable touchpad for DualShock 4 and DualSense controllers
        services.udev.extraRules = ''
          # Disable DS4 touchpad acting as mouse
          ATTRS{name}=="Sony Interactive Entertainment Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
          ATTRS{name}=="Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
          # For DualSense controllers
          ATTRS{name}=="Sony Interactive Entertainment DualSense Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
          ATTRS{name}=="DualSense Wireless Controller Touchpad", ENV{LIBINPUT_IGNORE_DEVICE}="1"
        '';
      };
  };
}
