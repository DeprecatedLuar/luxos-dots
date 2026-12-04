{ lib, ... }:
{
  options.hyprland.uwsm = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = "Session managed by uwsm instead of hyprland-session-start";
  };
}
