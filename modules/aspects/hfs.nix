{
  dotfiles-modules.hfs = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          hfsprogs
        ];
      };
  };
}
