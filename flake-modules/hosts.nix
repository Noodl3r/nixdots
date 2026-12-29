{ inputs, ... }:
let
  inherit (inputs)
    nixpkgs
    nvf
    home-manager
    nixneovimplugins
    nix-doom-emacs-unstraightened
    pi
    ;

  mkHost =
    host:
    nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {
        inherit host nixneovimplugins;
      };
      modules = [
        nvf.nixosModules.default
        ../configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = {
              inherit nix-doom-emacs-unstraightened;
              inherit pi;
            };
            users.noodl3 = import ../home.nix;
            backupFileExtension = "backup";
          };
        }
      ];
    };
in
{
  flake.nixosConfigurations = {
    multivac = mkHost "multivac";
    minivac = mkHost "minivac";
  };
}
