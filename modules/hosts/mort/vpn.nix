{hayes, ...}: {
  den.aspects.mort = {
    includes = [
      (hayes.nordvpn {
        endpoint = "us11981.nordvpn.com:51820";
        peerPublicKey = "pSLgVlx7sOW6EtjGok/Qsze4w5fJPjhivaPtrL1YOEs=";
      })
    ];

    nixos = {
      networking.wg-quick.interfaces.wgnord = {
        # NordVPN's own, so lookups for those devices don't go to the home router
        dns = ["103.86.96.100" "103.86.99.100"];

        postUp = ''
          ip -4 rule add to 100.64.0.0/10 lookup 52 priority 5200 || true
          ip -6 rule add to fd7a:115c:a1e0::/48 lookup 52 priority 5200 || true
          ip -4 rule add fwmark 0x80000/0xff0000 lookup main priority 5201 || true
          ip -6 rule add fwmark 0x80000/0xff0000 lookup main priority 5201 || true
        '';
        preDown = ''
          ip -4 rule del priority 5200 || true
          ip -6 rule del priority 5200 || true
          ip -4 rule del priority 5201 || true
          ip -6 rule del priority 5201 || true
        '';
      };

      networking.firewall = {
        extraCommands = ''
          ip46tables -t mangle -D FORWARD -i tailscale0 ! -o wgnord -j DROP 2>/dev/null || true
          ip46tables -t mangle -A FORWARD -i tailscale0 ! -o wgnord -j DROP
        '';
        extraStopCommands = ''
          ip46tables -t mangle -D FORWARD -i tailscale0 ! -o wgnord -j DROP 2>/dev/null || true
        '';
      };

      # A Pi has no clock battery. VPN servers refuse a clock that went backwards,
      # and with the VPN up the time could only be set through it.
      systemd.additionalUpstreamSystemUnits = ["systemd-time-wait-sync.service"];
      systemd.services.systemd-time-wait-sync.wantedBy = ["sysinit.target"];
      systemd.services.wg-quick-wgnord = {
        after = ["time-sync.target"];
        wants = ["time-sync.target"];
      };
    };
  };
}
