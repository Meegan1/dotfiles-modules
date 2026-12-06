{ den, ... }:
{
  dotfiles-modules.steam = {
    includes = [
      (den.provides.unfree [
        "steam"
        "steam-unwrapped"
      ])
    ];

    nixos =
      {
        pkgs,
        ...
      }:
      {
        programs.steam = {
          enable = true;

          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;

          package = pkgs.steam.override {
            extraPkgs =
              pkgs': with pkgs'; [
                libXcursor
                libXi
                libXinerama
                libXScrnSaver
                libpng
                libpulseaudio
                libvorbis
                stdenv.cc.cc.lib # Provides libstdc++.so.6
                libkrb5
                keyutils
                # Add other libraries as needed
              ];
          };

          extraCompatPackages = with pkgs; [
            proton-ge-bin
          ];

          # Fixes steam controller mouse input issues
          extest.enable = true;
        };

        programs.gamescope = {
          enable = true;
          capSysNice = false;
        };

        boot.kernel.sysctl = {
          # Disable split lock mitigation to improve performance
          # See: https://www.phoronix.com/news/Linux-Splitlock-Hurts-Gaming
          "kernel.split_lock_mitigate" = 0;
        };

        environment.systemPackages = with pkgs; [
          mangohud
          mangojuice
          protontricks
          gamescope-wsi
          umu-launcher
        ];
      };
  };
}
