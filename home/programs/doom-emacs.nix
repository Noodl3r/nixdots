{ nix-doom-emacs-unstraightened, ... }:
{
  imports = [
    (import ../../emacs/module.nix {
      inherit nix-doom-emacs-unstraightened;
      doomDir = ../../emacs/doom;
    })
  ];
}
