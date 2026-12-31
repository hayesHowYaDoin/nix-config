{
  hayes.vaultwarden = {
    dataDir ? "/var/lib/vaultwarden",
    port ? 8222,
    domain ? null,
    signupsAllowed ? false,
    ...
  }: {
    nixos = {config, ...}: {
      services.vaultwarden = {
        enable = true;
        config = {
          DATA_FOLDER = dataDir;
          DOMAIN =
            if domain != null
            then domain
            else "https://${config.networking.hostName}.zeedonk-eagle.ts.net:${toString port}";
          ROCKET_ADDRESS = "127.0.0.1"; # Needs HTTPS, so the host puts a proxy such as Tailscale Serve in front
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
