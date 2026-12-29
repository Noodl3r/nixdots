{ inputs, ... }:
let
  emacsModule = import ../emacs/module.nix {
    inherit (inputs) nix-doom-emacs-unstraightened;
    doomDir = ../emacs/doom;
  };
in
{
  flake.homeModules.emacs = emacsModule;
  flake.homeManagerModules.emacs = emacsModule;
}
