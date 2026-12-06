{
  dotfiles-modules.obs-studio = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          (writeShellScriptBin "obs" ''
            export __NV_DISABLE_EXPLICIT_SYNC=1
            exec ${obs-studio}/bin/obs "$@"
          '')
        ];

        xdg.desktopEntries.obs = {
          name = "OBS Studio";
          exec = "obs %U";
          icon = "obs";
          type = "Application";
          categories = [
            "AudioVideo"
            "Recorder"
          ];
        };
      };
  };
}
