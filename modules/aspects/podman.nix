{
  den,
  ...
}:
{
  dotfiles-modules.podman = {
    includes = [
      (den.provides.unfree [ "orbstack" ])
    ];

    hostModules.podman =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          podman
          podman-compose
        ];
      };

    # Full linux container stack; hosts add their users to the podman group.
    nixos =
      { pkgs, ... }:
      {
        virtualisation.containers.enable = true;

        virtualisation = {
          podman = {
            enable = true;

            # Create a `docker` alias for podman, to use it as a drop-in replacement
            dockerCompat = true;

            # Required for containers under podman-compose to be able to talk to each other
            defaultNetwork.settings.dns_enabled = true;

            dockerSocket.enable = true;
          };
        };

        hardware.nvidia-container-toolkit = {
          enable = true;
        };

        environment.systemPackages = with pkgs; [
          dive # look inside container image layers
          podman-tui # status of containers in the terminal
          docker-compose
        ];

        environment.sessionVariables = {
          # Required for podman to work with the docker socket
          DOCKER_HOST = "unix:///run/user/1000/podman/podman.sock";
        };

        boot.kernel.sysctl = {
          "net.ipv4.ip_unprivileged_port_start" = 80;
        };
      };

    darwin =
      { pkgs, ... }:
      {
        # OrbStack is the macOS container runtime (unfree)
        environment.systemPackages = with pkgs; [
          orbstack
        ];

        # Forward ports from 80 to 8080 and from 443 to 8443
        # for rootless podman containers
        services.pfRedirect = {
        enable = false;
        rules = [
          {
            interface = "lo0";
            fromPort = 80;
            toPort = 8080;
          }
          {
            interface = "en0";
            fromPort = 80;
            toPort = 8080;
          }
          {
            interface = "lo0";
            fromPort = 443;
            toPort = 8443;
          }
          {
            interface = "en0";
            fromPort = 443;
            toPort = 8443;
          }
        ];
      };
    };
  };
}
