{ pkgs ? import <nixpkgs> { } }:

{
  xlibre-xserver = pkgs.callPackage
    ./pkgs/by-name/xl/xlibre-xserver/package.nix
    { };
}
