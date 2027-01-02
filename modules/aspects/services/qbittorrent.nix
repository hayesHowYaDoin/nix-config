{
  # qBittorrent keeps its own settings, so set these in its web page:
  #   Downloads > Default Save Path: downloadsDir/complete
  #   Downloads > Keep incomplete torrents in: downloadsDir/incomplete
  #   Advanced > Network interface: the VPN, if there is one
  # On a new install, the password is in: journalctl -u qbittorrent
  hayes.qbittorrent = {
    downloadsDir,
    user ? "qbittorrent",
    dataDir ? "/var/lib/qbittorrent",
    port ? 8080,
    ...
  }: {
    name = "qbittorrent-svc/${user}";

    nixos = {pkgs, ...}: {
      environment.systemPackages = [pkgs.qbittorrent-nox];

      networking.firewall.allowedTCPPorts = [port];

      users.users.${user} = {
        isSystemUser = true;
        group = user;
        home = dataDir;
        createHome = true;
      };
      users.groups.${user} = {};

      systemd.services.qbittorrent = {
        description = "qBittorrent-nox (${user})";
        after = ["network-online.target"];
        wants = ["network-online.target"];
        wantedBy = ["multi-user.target"];

        serviceConfig = {
          Type = "simple";
          User = user;
          Group = user;
          ExecStart = "${pkgs.qbittorrent-nox}/bin/qbittorrent-nox --webui-port=${toString port} --profile=${dataDir}";
          Restart = "on-failure";
          RestartSec = "10s";

          NoNewPrivileges = true;
          PrivateTmp = true;
          PrivateDevices = true;
          ProtectSystem = "strict";
          ProtectHome = true;
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectKernelLogs = true;
          ProtectControlGroups = true;
          ProtectClock = true;
          ProtectHostname = true;
          ProtectProc = "invisible";
          RestrictNamespaces = true;
          RestrictRealtime = true;
          RestrictSUIDSGID = true;
          LockPersonality = true;
          MemoryDenyWriteExecute = true;
          RestrictAddressFamilies = ["AF_UNIX" "AF_INET" "AF_INET6" "AF_NETLINK"];
          SystemCallArchitectures = "native";
          SystemCallFilter = ["@system-service" "~@privileged" "~@resources"];
          CapabilityBoundingSet = [];
          AmbientCapabilities = [];
          # Listing the subfolders separately would turn moves between them into copies
          ReadWritePaths = [dataDir downloadsDir];
          UMask = "0077";
        };
      };

      # Only sets the owner of the folders, never of what's inside. Scanned files
      # are hardlinked into staging, so changing their group here would lock
      # Sonarr and Radarr out of them.
      systemd.tmpfiles.rules = [
        "d ${downloadsDir} 0700 ${user} ${user} -"
        "d ${downloadsDir}/incomplete 0700 ${user} ${user} -"
        "d ${downloadsDir}/complete 0700 ${user} ${user} -"
      ];
    };
  };
}
