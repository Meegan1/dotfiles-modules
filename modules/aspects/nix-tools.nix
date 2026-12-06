{
  dotfiles-modules.nix-tools = {
    nixos =
      { pkgs, ... }:
      let
        shash = pkgs.writeShellScriptBin "shash" ''
          nix hash convert --hash-algo sha256 $(nix-prefetch-url ''$1)
        '';
      in
      {
        environment.systemPackages = with pkgs; [
          shash
          nixd
          nixfmt
        ];
      };
  };
}
