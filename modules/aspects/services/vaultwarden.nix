{hayes, ...}: {
  hayes.vaultwarden = {
    dataDir ? "/var/lib/vaultwarden",
    port ? 8222,
    domain ? null,
    signupsAllowed ? false,
    ...
  }: {
    includes = [
      (hayes.tailscale-serve {
        name = "vaultwarden";
        inherit port;
      })
    ];

    nixos = {config, ...}: {
      services.vaultwarden = {
        enable = true;
        config = {
          DATA_FOLDER = dataDir;
          DOMAIN =
            if domain != null
            then domain
            else "https://${config.networking.hostName}.zeedonk-eagle.ts.net:${toString port}";
          ROCKET_ADDRESS = "127.0.0.1"; # Only reachable through Tailscale Serve
          ROCKET_PORT = port;
          SIGNUPS_ALLOWED = signupsAllowed;
        };
      };

      systemd.services.vaultwarden = {
        # Without its drive it would start with an empty vault
        unitConfig.RequiresMountsFor = [dataDir];
        serviceConfig.ReadWritePaths = [dataDir];
      };
    };
  };
}
