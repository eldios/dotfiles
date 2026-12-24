{pkgs, ...}: {
  system = {
    stateVersion = "25.11"; # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  };

  # 24 threads and 64GB here: allow more build parallelism than the
  # common default.
  nix.settings.cores = 12;

  services = {
    hardware = {
      openrgb = {
        enable = false;
        motherboard = "amd";
        package = pkgs.openrgb-with-all-plugins;
      };
    };

    # don't shutdown when power button is short-pressed
    logind.settings.Login.HandlePowerKey = "ignore";

    btrfs = {
      autoScrub = {
        enable = true;
        # Saturday: scrub runs for hours and gets a day without nix-gc or
        # docker-image-prune.
        interval = "Sat *-*-* 05:30:00";
      };
    };

    cloudflared.enable = true;

    # On by default with any graphical desktop.
    speechd.enable = false;

    xserver.videoDrivers = ["amdgpu"];
  };

  # https://wiki.archlinux.org/title/GPGPU#ICD_loader_(libOpenCL.so)
  environment.etc."ld.so.conf.d/00-usrlib.conf".text = "/usr/lib";

  # VDPAU on top of the VA-API stack the gpu-amd aspect installs.
  hardware.graphics.extraPackages = with pkgs; [
    libvdpau-va-gl
    libva-vdpau-driver
  ];
}
# vim: set ts=2 sw=2 et ai list nu

