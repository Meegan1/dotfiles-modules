{
  dotfiles-modules.localsend = {
    # The NixOS module opens the firewall and registers the local discovery
    # service; darwin handles that outside nix.
    nixos = {
      programs.localsend.enable = true;
    };

    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          (
            # Workaround for nixpkgs https://github.com/NixOS/nixpkgs/pull/597053
            # (merged 2026-12-03): the dart fixup hook writes quoted and
            # unexpanded paths into the wrapper's LD_LIBRARY_PATH, so
            # localsend_app aborts with "libz.so.1: cannot open shared object
            # file". Give the app ELF a direct zlib RUNPATH instead; drop the
            # override once nixos-unstable advances past the fix.
            if stdenv.hostPlatform.isLinux then
              localsend.overrideAttrs (old: {
                postFixup = (old.postFixup or "") + ''
                  patchelf --add-rpath ${zlib}/lib "$out/app/localsend/localsend_app"
                '';
              })
            else
              localsend
          )
        ];
      };
  };
}
