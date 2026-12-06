{
  dotfiles-modules.realtime-audio = {
    nixos = {
      security.pam.loginLimits = [
        {
          domain = "@audio";
          item = "memlock";
          type = "-";
          value = "unlimited";
        }
        {
          domain = "@audio";
          item = "rtprio";
          type = "-";
          value = "99";
        }
        {
          domain = "@audio";
          item = "nofile";
          type = "soft";
          value = "999999";
        }
        {
          domain = "@audio";
          item = "nofile";
          type = "hard";
          value = "999999";
        }
      ];

      services.udev.extraRules = ''
        KERNEL=="rtc0", GROUP="audio"
        KERNEL=="hpet", GROUP="audio"
      '';

      users.users.meegan1.extraGroups = [ "audio" ];

      powerManagement.cpuFreqGovernor = "performance";
    };
  };
}
