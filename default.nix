{ pkgs ? import <nixpkgs> { } }:
{
  shutter-encoder = pkgs.callPackage ./pkgs/shutter-encoder { };
  ytm-rs = pkgs.callPackage ./pkgs/ytm-rs { };
}
