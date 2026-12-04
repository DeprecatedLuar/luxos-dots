{ pkgs, ... }:

{
 #──[Drawing Tablets]───────────────────────────────────────────────────────
 services.xserver.wacom.enable = true;
 services.xserver.digimend.enable = true;
 hardware.opentabletdriver.enable = true;

 environment.systemPackages = with pkgs; [
   libwacom
 ];
}
