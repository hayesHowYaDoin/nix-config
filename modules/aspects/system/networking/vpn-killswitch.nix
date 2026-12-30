{
  # Keeps everything off the real network except what has to use it. If the
  # firewall isn't loaded, that network is off too, so nothing can leak.
  hayes.vpn-killswitch = {
    interface, # The real network connection
    vpnInterface ? "wgnord",
    vpnPort ? 51820,
    ...
  }: {
    nixos = {
      config,
      lib,
      pkgs,
      ...
    }: let
      lockdown = ["nftables.service" "wg-quick-${vpnInterface}.service"];
    in {
      options.vpn.services = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [];
        description = ''
          Services that may only use the VPN and Tailscale. This is on top of the
          firewall, for programs that would go around the VPN if they could.
          It doesn't reach programs inside containers.
        '';
      };

      config = {
        environment.systemPackages = [pkgs.nftables];

        # Route all DNS through Tailscale's MagicDNS at 100.100.100.100.
        # Allows for non-ISP resolver and prevents need to manually diagnose
        # changes in VPN domain.
        services.resolved.settings.Resolve = {
          DNS = ["100.100.100.100"];
          Domains = ["~."];
        };

        networking.nftables.enable = true;
        networking.nftables.tables.killswitch = {
          family = "inet";
          content = ''
            chain output {
              type filter hook output priority filter; policy drop;

              oifname "lo" accept
              oifname "${vpnInterface}" accept
              oifname "tailscale0" accept

              # WireGuard and Tailscale mark their own encrypted packets, which
              # ordinary programs aren't allowed to do. Don't match on a service's
              # cgroup: that fails at boot, and took the whole firewall with it.
              meta mark ${toString vpnPort} udp dport ${toString vpnPort} accept
              meta mark & 0x00ff0000 == 0x00080000 accept

              udp sport 68 udp dport 67 accept
            }
          '';
        };

        systemd.services = lib.mkMerge [
          {
            # Runs when the firewall stops, and also when it fails to start
            nftables.serviceConfig.ExecStopPost = pkgs.writeShellScript "disconnect-without-firewall" ''
              ${lib.getExe' pkgs.iproute2 "ip"} link set ${interface} down || true
            '';

            # Brings the network up, so it has to wait for the firewall
            dhcpcd = {
              requires = ["nftables.service"];
              after = ["nftables.service"];
            };
          }

          (lib.genAttrs config.vpn.services (_: {
            # Stops whenever the VPN or the firewall does
            bindsTo = lockdown;
            after = lockdown;
            wantedBy = ["wg-quick-${vpnInterface}.service"];

            # The kernel enforces this separately from the firewall
            serviceConfig.RestrictNetworkInterfaces = ["lo" vpnInterface "tailscale0"];
          }))
        ];

        # The VPN has no IPv6 address, so IPv6 could only ever go around it
        boot.kernel.sysctl."net.ipv6.conf.${interface}.disable_ipv6" = 1;
        networking.dhcpcd.extraConfig = ''
          interface ${interface}
          noipv6
        '';

        assertions =
          [
            {
              assertion = config.networking.useDHCP && !config.networking.networkmanager.enable && !config.networking.useNetworkd;
              message = "vpn-killswitch only holds the network back when dhcpcd is what starts it.";
            }
          ]
          ++ map (name: {
            # Otherwise a typo would leave the real service without its limit
            assertion = config.systemd.services.${name}.serviceConfig ? ExecStart;
            message = "vpn.services lists \"${name}\", but there is no such service.";
          })
          config.vpn.services;
      };
    };
  };
}
