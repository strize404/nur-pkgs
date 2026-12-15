{
  description = "strize404's Nix packages";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      mine = import ./default.nix { inherit pkgs; };
    in {
      packages.${system} = mine // { default = mine.shutter-encoder; };
      overlays.default = final: prev: import ./default.nix { pkgs = final; };
    };
}
