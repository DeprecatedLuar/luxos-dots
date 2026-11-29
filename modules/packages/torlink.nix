{ inputs, pkgs, ... }:

{
  luxos.inputs.torlink = {
    url = "github:baairon/torlink";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  environment.systemPackages = [
    inputs.torlink.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
