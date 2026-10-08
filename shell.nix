{ pkgs ? import <nixpkgs> { } }:

let
  googleSansFlex = pkgs.callPackage ./default.nix { };
in
pkgs.mkShell {
  packages = [
    googleSansFlex
    pkgs.fontconfig
    pkgs.python3Packages.fonttools
  ];
}
