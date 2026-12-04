{ config, lib, pkgs, luxos, ... }:
let
  cfg = config.hyprland;
  sessionTarget = "hyprland-session.target";
  sessionEnv = "WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE";

  # called from Hyprland autostart; activates graphical-session.target without uwsm
  sessionStart = pkgs.writeShellScriptBin "hyprland-session-start" ''
    set -e
    ${pkgs.dbus}/bin/dbus-update-activation-environment --systemd ${sessionEnv}
    # stop first: a target left active by a previous login makes start a no-op
    ${pkgs.systemd}/bin/systemctl --user stop ${sessionTarget}
    ${pkgs.systemd}/bin/systemctl --user start ${sessionTarget}
  '';
in
{
  imports = luxos.modules [ "wayland" ];

  config = lib.mkMerge [
    {
      programs.hyprland.enable = true;
      programs.hyprland.package = pkgs.unstable.hyprland;
      programs.hyprland.withUWSM = cfg.uwsm;

      environment.systemPackages = with pkgs.unstable; [
        hyprsunset
        grimblast
        hypridle
        hyprpicker
        swayimg
      ];

      systemd.user.services.polkit-gnome-agent = {
        description = "polkit-gnome authentication agent";
        wantedBy = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.unstable.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
          Restart = "on-failure";
          RestartSec = 1;
        };
      };
    }

    (lib.mkIf (!cfg.uwsm) {
      environment.systemPackages = [ sessionStart ];

      systemd.user.targets.hyprland-session = {
        description = "Hyprland session";
        bindsTo = [ "graphical-session.target" ];
        wants = [ "graphical-session-pre.target" "xdg-desktop-autostart.target" ];
        after = [ "graphical-session-pre.target" ];
      };
    })
  ];
}
