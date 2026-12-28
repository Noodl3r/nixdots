{
  description = "noodl3's Doom Emacs configuration";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
    nix-doom-emacs-unstraightened = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs = {
        doomdir.url = "./doom";
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-doom-emacs-unstraightened,
      ...
    }:
    let
      emacsModule = import ./module.nix {
        inherit nix-doom-emacs-unstraightened;
        doomDir = ./doom;
      };
    in
    {
      # Import this from another flake's home-manager configuration.
      homeModules = {
        default = emacsModule;
        emacs = emacsModule;
      };
      homeManagerModules = self.homeModules;

      # Standalone runnable Emacs/Doom builds.
      packages = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          doom = nix-doom-emacs-unstraightened.lib.doomFromPackages pkgs {
            doomDir = ./doom;
            doomLocalDir = "~/.local/share/nix-doom";
            emacs = pkgs.emacs-gtk;
            extraPackages = epkgs: [
              epkgs.treesit-grammars.with-all-grammars
            ];
          };
        in
        {
          default = doom.emacsWithDoom;
          emacs = doom.emacsWithDoom;
          doom-emacs = doom.doomEmacs;
        }
      );
    };
}
