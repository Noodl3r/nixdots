{
  description = "noodl3's Doom Emacs configuration";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:denful/import-tree";
    nix-doom-emacs-unstraightened = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs = {
        doomdir.url = "./doom";
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      # Every file in ./modules is a flake-parts module and is picked up
      # automatically. Drop in a new file to add another aspect.
      imports = [ (inputs.import-tree ./modules) ];
      systems = [ "x86_64-linux" ];
    };
}
