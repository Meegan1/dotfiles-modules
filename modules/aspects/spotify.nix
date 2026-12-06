{
  dotfiles-modules.spotify = {
    homeManager = {
      services.flatpak.packages = [
        "com.spotify.Client"
      ];
    };
  };
}
