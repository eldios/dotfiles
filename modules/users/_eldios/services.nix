{...}: {
  # Start, stop and restart changed user units on switch.
  systemd.user.startServices = "sd-switch";

  services = {
    syncthing = {
      enable = true;
    };
  }; # EOM services
}
# EOF
# vim: set ts=2 sw=2 et ai list nu

