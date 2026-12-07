{ dotfiles-modules, ... }:
{
  dotfiles-modules.skhd =
    { user, ... }:
    {
      homeManager =
        { config, lib, pkgs, ... }:
        lib.mkMerge [
          {
            services.skhd.enable = true;
            services.skhd.package = pkgs.callPackage ./_package.nix { };

            # macOS TCC keys Accessibility grants on the invoked binary path.
            # The HM-generated agent embeds per-generation store paths, so
            # every switch re-registers the job, re-prompts for permission,
            # and leaves a stale grant behind. Point the agent at the stable
            # profile symlink instead — one persistent grant.
            launchd.agents.skhd.config.ProgramArguments =
              lib.mkForce [
                "/bin/sh"
                "-c"
                "/bin/wait4path /nix/store && exec ${config.home.profileDirectory}/bin/skhd"
              ];
          }

          (lib.mkIf (user.hasAspect dotfiles-modules.yabai) {
            services.skhd.config = ./config/yabai/skhdrc;
          })

          (lib.mkIf (user.hasAspect dotfiles-modules.aerospace) {
            services.skhd.config = ./config/aerospace/skhdrc;
          })
        ];
    };
}
