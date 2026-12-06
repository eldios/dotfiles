# Overlay: vm-curator
#
# TUI for desktop QEMU/KVM virtual machines (3D acceleration, no libvirt).
# Packaged by upstream's own flake; the input follows nixpkgs-unstable, so it
# builds against the same package set as the rest of this config.
# Upstream flake rather than nixpkgs, to follow release tags.
{vm-curator, ...}: self: super: {
  vm-curator = vm-curator.packages.${super.stdenv.hostPlatform.system}.default;
}
# vim: set ts=2 sw=2 et ai list nu

