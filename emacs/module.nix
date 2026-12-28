# Reusable home-manager module for my Doom Emacs setup.
#
# Use it from another flake with:
#   inputs.emacs.url = "github:Noodl3/dotfiles?dir=emacs";
#   # then add inputs.emacs.homeModules.default to your home-manager modules.
{ nix-doom-emacs-unstraightened, doomDir }:
{ pkgs, ... }:
{
  imports = [ nix-doom-emacs-unstraightened.homeModule ];

  programs.doom-emacs = {
    enable = true;
    inherit doomDir;
    emacs = pkgs.emacs-gtk;
    extraPackages = epkgs: [
      epkgs.treesit-grammars.with-all-grammars
    ];
  };
}
