# A minimal canary fleet so `nix flake check` (locally and in CI) actually
# evaluates the library's aspects on both platforms. Keep the included
# aspects cheap to evaluate but representative of each class.
{ den, dotfiles-modules, ... }:
{
  den.hosts.x86_64-linux.canary-nixos.users.canary = { };
  den.hosts.aarch64-darwin.canary-darwin.users.canary = { };

  den.aspects.canary = {
    includes = [
      dotfiles-modules.bash
      # exercises devenv's patched-nixpkgs IFD on both platforms (the CI
      # runners substitute it from devenv's cache when cross-evaluating)
      dotfiles-modules.devenv
      dotfiles-modules.fzf
      dotfiles-modules.git
      dotfiles-modules.kubernetes
      dotfiles-modules.starship
      dotfiles-modules.tldr
      dotfiles-modules.tmux
      dotfiles-modules.zoxide
      dotfiles-modules.zsh
    ];
  };

  den.aspects.canary-nixos = {
    # Eval-only host: a bootable-looking but non-buildable stub is enough
    # for `nix flake check` to exercise the aspects.
    nixos = {
      boot.loader.systemd-boot.enable = true;
      fileSystems."/" = {
        device = "/dev/disk/by-label/canary";
        fsType = "ext4";
      };
    };

    provides.canary.includes = [
      den.provides.primary-user
    ];
  };

  den.aspects.canary-darwin.provides.canary.includes = [
    den.provides.primary-user
  ];
}
