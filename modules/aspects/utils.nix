{
  dotfiles-modules.utils = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        zip
        unzip
        ripgrep
      ];
    };
  };
}
