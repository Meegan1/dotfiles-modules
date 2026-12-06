{
  dotfiles-modules.cpp = {
    homeManager =
      {
        pkgs,
        ...
      }:
      {
        home.packages = with pkgs; [
          # C++ Build Tools
          cmake
          ninja
          gnumake
        ];
      };
  };
}
