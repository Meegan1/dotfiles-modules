{
  dotfiles-modules.utils = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        zip
        unzip
        ripgrep
      ];
    };

    darwin = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        curl
        wget
        fd
        ripgrep
        tree
        watch
        pv
        yq
        ffmpeg
      ];
    };
  };
}
