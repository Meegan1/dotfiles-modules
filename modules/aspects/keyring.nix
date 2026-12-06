{
  dotfiles-modules.keyring = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        services.gnome-keyring.enable = true;
        home.packages = with pkgs; [
          gcr_4
        ]; # Provides org.gnome.keyring.SystemPrompter
      };
  };
}
