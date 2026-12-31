{
  hayes.immich = {
    mediaLocation,
    port ? 2283,
    ...
  }: {
    nixos = {
      services.immich = {
        enable = true;
        inherit port;
        host = "0.0.0.0";
        inherit mediaLocation;
      };

      users.groups.users.members = ["immich"];

      systemd.services.immich-server = {
        # Without its drive every photo would look missing, and uploads would go to the wrong disk
        unitConfig.RequiresMountsFor = [mediaLocation];
        serviceConfig.ReadWritePaths = [mediaLocation];
      };
      systemd.services.immich-machine-learning = {
        unitConfig.RequiresMountsFor = [mediaLocation];
        serviceConfig.ReadWritePaths = [mediaLocation];
      };

      networking.firewall.allowedTCPPorts = [port];
    };
  };
}
