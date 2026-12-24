# Applications started with the graphical session. Hyprland never activates
# xdg-desktop-autostart.target, so entries in ~/.config/autostart do not run.
{
  lib,
  pkgs,
  ...
}: let
  sessionApp = description: service: {
    Unit = {
      Description = description;
      Requires = ["tray.target"];
      After = ["graphical-session.target" "tray.target"];
      PartOf = ["graphical-session.target"];
    };
    Service = {Restart = "on-failure";} // service;
    Install.WantedBy = ["graphical-session.target"];
  };
in {
  services = {
    blueman-applet.enable = true;

    # Enabled for every graphical host by the desktop-gui aspect.
    keybase.enable = lib.mkForce false;
    kbfs.enable = lib.mkForce false;
  };

  systemd.user.services = {
    # The backup scheduler runs inside this process.
    vorta = sessionApp "Vorta backup scheduler" {
      # --daemonize is the only flag that keeps the window closed; it forks.
      Type = "forking";
      ExecStart = "${lib.getExe' pkgs.vorta "vorta"} --daemonize";
    };

    streamcontroller = sessionApp "StreamController" {
      ExecStart = "${lib.getExe' pkgs.streamcontroller "streamcontroller"} -b";
    };
  };
}
# vim: set ts=2 sw=2 et ai list nu

