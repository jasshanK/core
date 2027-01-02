{ pkgs, ... }:
{
  environment.systemPackages = [
    (pkgs.callPackage ./pkgs/herdr-app.nix {
      herdr-core = pkgs.callPackage ./pkgs/herdr-core.nix { };
    })
  ];
}
