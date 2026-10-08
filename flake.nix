{
  description = "Google Sans Flex typeface packaged for Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  nixConfig = {
    extra-substituters = [
      "https://stringptr.cachix.org"
    ];

    extra-trusted-public-keys = [
      "stringptr.cachix.org-1:QqkadKBexul9n15fldZGqAoxos14/5PfHVoL6O91EKk="
    ];
  };

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      packagesFor =
        system:
        let
          font = nixpkgs.legacyPackages.${system}.callPackage ./default.nix { };
        in
        {
          default = font;
          google-sans-flex = font;
          inherit (font) android figma tv workspace;
        };
    in
    {
      packages = forAllSystems packagesFor;
      checks = forAllSystems (system: self.packages.${system});
      devShells = forAllSystems (system: {
        default = import ./shell.nix { pkgs = nixpkgs.legacyPackages.${system}; };
      });
    };
}
