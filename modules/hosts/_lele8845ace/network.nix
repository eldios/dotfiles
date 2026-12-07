{inputs, ...}: let
  inherit (import "${inputs.secrets}/network.nix") lan;
in {
  # Rename interfaces based on MAC address to predictable names
  systemd.network.links = {
    "10-eno0" = {
      matchConfig.MACAddress = "10:ff:e0:3d:a0:7d";
      linkConfig.Name = "eno0";
    };
    "10-wlan0" = {
      matchConfig.MACAddress = "e8:47:3a:e7:f6:59";
      linkConfig.Name = "wlan0";
    };
  };

  networking = {
    usePredictableInterfaceNames = false; # Names come from systemd.network.links
    networkmanager = {
      enable = true;
      # eno0/br0 are owned by the scripted bridge below. Left to NetworkManager
      # it claims eno0 with a standalone "Wired connection 1", leaving br0
      # slave-less and DOWN (no LAN/.40, no VM bridging). wlan0 stays NM-managed.
      unmanaged = [
        "eno0"
        "br0"
      ];
      # Default backend on purpose: NM writes through resolvconf, which feeds
      # dnsmasq its upstreams. Tailscale must not fight over resolv.conf, hence
      # `tailscale set --accept-dns=false`; the tailnet is served by the
      # split-DNS route of the dns aspect.
    };

    bridges = {
      br0 = {
        interfaces = ["eno0"];
      };
    };

    interfaces = {
      br0 = {
        useDHCP = true;
        # Static IP: stable address for Clevis/Tang (also reused in initrd).
        ipv4.addresses = [
          {
            address = lan.hosts.lele8845ace;
            inherit (lan) prefixLength;
          }
        ];
      };
    };

    hostId = "d34d0008"; # unique per host (ZFS pool ownership)

    firewall = {
      enable = true;

      allowedTCPPorts = [
        24800 # input-leap default port
      ];

      checkReversePath = false;
      trustedInterfaces = ["br0"];
    };
  };
}
# vim: set ts=2 sw=2 et ai list nu

