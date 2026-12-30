{
  self,
  inputs,
  ...
}: {
  # Tries to get out of blackbart's lockdown in virtual machines, using its real
  # rules.
  flake.checks.x86_64-linux.killswitch = let
    inherit (pkgs) lib;
    pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
    keys = import "${inputs.nixpkgs}/nixos/tests/wireguard/snakeoil-keys.nix";
    real = self.nixosConfigurations.blackbart.config;
    inherit (real.systemd.services) dhcpcd nftables;
    services = real.vpn.services;
    interfaces = map (name: toString real.systemd.services.${name}.serviceConfig.RestrictNetworkInterfaces) services;
    inherit (real.networking.nftables.tables) killswitch;

    locked = {lib, ...}: {
      virtualisation.vlans = [];
      virtualisation.interfaces.eno1 = {
        vlan = 1;
        assignIP = false;
      };
      environment.systemPackages = [pkgs.curl pkgs.nftables pkgs.wireguard-tools];

      networking = {
        useDHCP = lib.mkForce true;
        dhcpcd = {
          denyInterfaces = ["eth0"];
          inherit (real.networking.dhcpcd) extraConfig;
        };
        nftables = {
          enable = true;
          tables.killswitch = {inherit (killswitch) family content;};
        };
        wg-quick.interfaces.wgnord = {
          address = ["10.5.0.2/16"];
          inherit (keys.peer0) privateKey;
          peers = [
            {
              inherit (keys.peer1) publicKey;
              endpoint = "192.168.1.250:51820";
              allowedIPs = ["0.0.0.0/0" "::/0"];
              persistentKeepalive = 25;
            }
          ];
        };
      };

      boot.kernel.sysctl."net.ipv6.conf.eno1.disable_ipv6" = real.boot.kernel.sysctl."net.ipv6.conf.eno1.disable_ipv6";

      systemd.services =
        {
          nftables.serviceConfig = {inherit (nftables.serviceConfig) ExecStopPost;};
          dhcpcd = {inherit (dhcpcd) requires after;};
        }
        // lib.genAttrs services (name: {
          inherit (real.systemd.services.${name}) after bindsTo wantedBy;
          serviceConfig = {
            ExecStart = "${pkgs.coreutils}/bin/sleep infinity";
            inherit (real.systemd.services.${name}.serviceConfig) RestrictNetworkInterfaces;
          };
        });
    };
  in
    pkgs.testers.runNixOSTest {
      name = "killswitch";

      nodes = {
        # The internet and the VPN server
        outside = {lib, ...}: {
          virtualisation.vlans = [1];
          environment.systemPackages = [pkgs.tcpdump];
          networking = {
            firewall.enable = false;
            interfaces.eth1.ipv4.addresses = lib.mkForce [
              {
                address = "192.168.1.250";
                prefixLength = 24;
              }
            ];
            wireguard.interfaces.vpn = {
              ips = ["10.5.0.1/16"];
              listenPort = 51820;
              inherit (keys.peer1) privateKey;
              peers = [
                {
                  inherit (keys.peer0) publicKey;
                  allowedIPs = ["10.5.0.2/32"];
                }
              ];
            };
          };
          services.dnsmasq = {
            enable = true;
            settings = {
              port = 0;
              interface = "eth1";
              dhcp-range = "192.168.1.100,192.168.1.150,1h";
              dhcp-option = "option:router,192.168.1.250";
            };
          };
          services.nginx = {
            enable = true;
            virtualHosts.default = {
              default = true;
              locations."/".return = "200 reached";
            };
          };
        };

        blackbart = locked;

        # The same, with a firewall that can't load
        broken = {lib, ...}: {
          imports = [locked];
          networking.nftables = {
            checkRuleset = false;
            tables.killswitch.content = lib.mkAfter "chain broken { not a rule }";
          };
        };
      };

      testScript = ''
        direct = "curl -sS --max-time 5 --interface eno1 http://192.168.1.250"
        services = ${builtins.toJSON services}
        limits = ${builtins.toJSON (lib.unique interfaces)}
        assert services, "blackbart has no services limited to the VPN"

        def stopped(machine):
            for service in services:
                machine.fail(f"systemctl is-active {service}")

        def running(machine):
            for service in services:
                machine.wait_for_unit(f"{service}.service")

        def check_locked():
            blackbart.wait_for_unit("wg-quick-wgnord.service")
            blackbart.succeed("systemctl is-active nftables dhcpcd")
            running(blackbart)
            blackbart.wait_until_succeeds("curl -sS --max-time 5 http://10.5.0.1 | grep reached", timeout=60)
            blackbart.fail(direct)
            # No IPv6 address to leak from
            blackbart.fail("ip -6 addr show dev eno1 | grep inet6")

        outside.start()
        outside.wait_for_unit("nginx.service")
        outside.wait_for_unit("dnsmasq.service")
        outside.succeed("tcpdump -i eth1 -w /tmp/all.pcap -U >/dev/null 2>&1 &")

        with subtest("Locked down from the first boot, with the VPN working"):
            blackbart.start()
            check_locked()

        with subtest("Still locked down after a restart"):
            blackbart.shutdown()
            blackbart.start()
            check_locked()

        with subtest("Only the VPN and DHCP ever used the real network"):
            outside.succeed("sleep 2")
            leaked = outside.succeed("tcpdump -nr /tmp/all.pcap 'ip and not src 192.168.1.250 and not udp port 51820 and not udp port 67' 2>/dev/null")
            assert leaked == "", leaked

        with subtest("Without the firewall rules, only each service's own limit is left"):
            blackbart.succeed("ip link add tailscale0 type dummy || true")
            blackbart.succeed("nft delete table inet killswitch")
            # Proves that the tests above can detect a leak
            blackbart.succeed(direct + " | grep reached")
            for limit in limits:
                limited = f"systemd-run --wait --collect --pipe -p 'RestrictNetworkInterfaces={limit}' "
                blackbart.fail(limited + direct)
                blackbart.succeed(limited + "curl -sS --max-time 5 http://10.5.0.1 | grep reached")

        with subtest("Stopping the VPN stops the limited services"):
            blackbart.succeed("systemctl reload nftables")
            blackbart.fail(direct)
            blackbart.succeed("systemctl stop wg-quick-wgnord")
            stopped(blackbart)
            blackbart.fail(direct)
            blackbart.succeed("systemctl start wg-quick-wgnord")
            running(blackbart)

        with subtest("Stopping the firewall disconnects the network"):
            blackbart.succeed("systemctl stop nftables")
            stopped(blackbart)
            blackbart.fail("ip link show dev eno1 | grep 'state UP'")
            blackbart.fail(direct)

        with subtest("A firewall that can't load means no network at all"):
            broken.start()
            broken.wait_until_succeeds("systemctl is-failed nftables")
            broken.sleep(40)
            broken.fail("systemctl is-active dhcpcd")
            stopped(broken)
            broken.fail("ip -4 addr show dev eno1 | grep inet")
            broken.fail(direct)
      '';
    };
}
