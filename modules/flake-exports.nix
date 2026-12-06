# Exposes the library to consumer flakes. Consumers import
# `flakeModules.dendritic`, which pulls in this library's module tree from
# their own pinned `dotfiles-modules` input.
{ inputs, ... }:
{
  flake.flakeModule = import ../nix/flakeModule.nix;

  flake.flakeModules.dendritic = import ../nix/dendritic.nix;
}
