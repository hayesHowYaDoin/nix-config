{
  # Automatic btrfs snapshots with btrbk
  # Snapshots are taken on a schedule and pruned automatically
  hayes.btrbk = {
    snapshotDir ? "/.snapshots",
    ...
  }: {
    nixos = {
      # Ensure snapshot directory exists
      systemd.tmpfiles.rules = [
        "d ${snapshotDir} 0750 root root -"
      ];

      services.btrbk.instances.default = {
        onCalendar = "hourly";
        settings = {
          timestamp_format = "long";
          snapshot_preserve_min = "2d";
          snapshot_preserve = "7d 4w 2m";

          volume."/" = {
            snapshot_dir = snapshotDir;

            # Snapshot root subvolume
            subvolume."@" = {
              snapshot_name = "root";
            };

            # Snapshot home subvolume
            subvolume."@home" = {
              snapshot_name = "home";
            };
          };
        };
      };
    };
  };
}
