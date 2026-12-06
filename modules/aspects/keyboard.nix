{
  dotfiles-modules.keyboard = {
    nixos = {
      console.keyMap = "uk";

      services.keyd = {
        enable = true;

        keyboards.default = {
          ids = [ "*" ];
          settings = {
            shift = {
              "2" = "S-apostrophe"; # Shift+2 -> @
              "apostrophe" = "S-2"; # Shift+' -> "
            };
          };
        };
      };
    };
  };
}
