{
  dotfiles-modules.mkcert-trust = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          (pkgs.writeShellApplication {
            name = "mkcert-trust";

            runtimeInputs = with pkgs; [
              coreutils
              findutils
              gawk
              gnugrep
              gnused
              nix
              openssl
              procps
            ];

            text = builtins.readFile ./scripts/mkcert-trust.sh;
          })
        ];
      };
  };
}
