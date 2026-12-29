{ inputs, ... }:
let
  emacsModule = import ../module.nix {
    inherit (inputs) nix-doom-emacs-unstraightened;
    doomDir = ../doom;
  };
in
{
  flake.homeModules = {
    default = emacsModule;
    emacs = emacsModule;
  };
  flake.homeManagerModules = {
    default = emacsModule;
    emacs = emacsModule;
  };

  perSystem =
    { pkgs, ... }:
    let
      doom = inputs.nix-doom-emacs-unstraightened.lib.doomFromPackages pkgs {
        doomDir = ../doom;
        doomLocalDir = "~/.local/share/nix-doom";
        emacs = pkgs.emacs-gtk;
        extraPackages = epkgs: [
          epkgs.treesit-grammars.with-all-grammars
        ];
      };
    in
    {
      packages = {
        default = doom.emacsWithDoom;
        emacs = doom.emacsWithDoom;
        doom-emacs = doom.doomEmacs;
      };
    };
}
