{
  den,
  ...
}:
{
  dotfiles-modules._1password = {
    includes = [
      (den.provides.unfree [
        "1password"
        "1password-cli"
      ])
    ];

    nixos = {
      programs._1password.enable = true;
      programs._1password-gui.enable = true;
      programs._1password-gui.polkitPolicyOwners = [
        "meegan1"
      ];

      environment.etc = {
        "1password/custom_allowed_browsers" = {
          text = ''
            zen-beta
            zen
            .zen-wrapped
          '';
          mode = "0755";
        };
      };

      # Configure SSH to use 1Password's SSH agent
      programs.ssh = {
        extraConfig = ''
          Host *
            IdentityAgent ~/.1password/agent.sock
        '';
      };
    };

    # macOS: the 1Password app itself is installed outside nix; wire up the
    # CLI.
    darwin =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          _1password-cli
        ];
      };

    homeManager =
      { pkgs, config, lib, ... }:
      lib.mkMerge [
        (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          systemd.user.services._1password = {
            Install = {
              WantedBy = [ config.wayland.systemd.target ];
            };

            Unit = {
              Description = "1Password GUI";
              After = [ config.wayland.systemd.target ];
              PartOf = [ config.wayland.systemd.target ];
            };

            Service = {
              ExecStart = "${pkgs._1password-gui}/bin/1password --silent";
              Restart = "on-failure";
              RestartSec = "5s";
            };
          };
        })

        # 1Password's SSH agent socket (app-managed on darwin), and
        # pam-reattach so pam sessions can find the user's launchd session.
        (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          home.sessionVariables.SSH_AUTH_SOCK = "${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock";

          home.packages = with pkgs; [
            pam-reattach
          ];
        })
      ];
  };
}
