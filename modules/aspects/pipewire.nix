{
  dotfiles-modules.pipewire = {
    nixos =
      { pkgs, ... }:
      {
        security.rtkit.enable = true;

        # JACK support: the deprecated services.pipewire.jack.enable exported
        # pipewire's jack libs via a global LD_LIBRARY_PATH. Instead, install
        # the jack output so `pw-jack <app>` can wrap JACK-only clients.
        environment.systemPackages = [ pkgs.pipewire.jack ];

        services.pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;

          extraConfig.pipewire = {
            "context.properties" = {
              "default.clock.rate" = 96000;
              "default.clock.allowed-rates" = [
                44100
                48000
                96000
                192000
              ];
            };
          };

          wireplumber.extraConfig = {
            "51-spdif-rate" = {
              "monitor.alsa.rules" = [
                {
                  matches = [
                    { "node.name" = "alsa_output.usb-Generic_USB_Audio-00.HiFi__SPDIF__sink"; }
                  ];
                  actions = {
                    update-props = {
                      "audio.rate" = 96000;
                    };
                  };
                }
                {
                  matches = [
                    { "node.name" = "alsa_output.usb-CalDigit__Inc._CalDigit_Thunderbolt_3_Audio-00.iec958-stereo"; }
                  ];
                  actions = {
                    update-props = {
                      "audio.format" = "S24LE";
                      "audio.rate" = 96000;
                    };
                  };
                }
              ];
            };
          };
        };
      };
  };
}
