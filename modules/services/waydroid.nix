{ ... }:

let
  bridgeInterface = "waydroid0";
in
{
  virtualisation.waydroid.enable = true;
  networking.firewall.trustedInterfaces = [ bridgeInterface ];
}
