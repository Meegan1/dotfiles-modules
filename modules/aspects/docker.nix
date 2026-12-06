{
  dotfiles-modules.docker = {
    nixos =
      { pkgs, ... }:
      {
        virtualisation.containers.enable = true;

        virtualisation = {
          docker = {
            enable = true;
            extraOptions = "--insecure-registry 192.168.1.37:5000";
          };
        };

        hardware.nvidia-container-toolkit = {
          # This is causing issues with boot, so disabling for now
          enable = false;
        };

        environment.systemPackages = with pkgs; [
          dive # look inside container image layers
          docker-compose
        ];

        users.extraGroups.docker.members = [ "meegan1" ];
      };
  };
}
