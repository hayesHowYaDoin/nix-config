{
  # Only reports what it finds: a false alarm shouldn't move anyone's files.
  # A detection fails the unit, and `journalctl -u clamav-scan` names the file.
  hayes.clamav-scan = {
    scanDirs,
    excludeDirs ? [],
    schedule ? "02:00",
    ...
  }: {
    nixos = {
      lib,
      pkgs,
      ...
    }: {
      services.clamav.updater.enable = true;

      systemd.services.clamav-scan = {
        description = "Virus scan of ${lib.concatStringsSep ", " scanDirs}";
        after = ["clamav-freshclam.service"];
        unitConfig.RequiresMountsFor = scanDirs;

        serviceConfig = {
          Type = "oneshot";
          Nice = 19;
          IOSchedulingClass = "idle";
          ExecStart = lib.escapeShellArgs (
            [(lib.getExe' pkgs.clamav "clamscan") "--recursive" "--infected"]
            ++ map (dir: "--exclude-dir=^${lib.escapeRegex dir}(/|$)") excludeDirs
            ++ scanDirs
          );
        };
      };

      systemd.timers.clamav-scan = {
        wantedBy = ["timers.target"];
        timerConfig = {
          OnCalendar = schedule;
          Persistent = true;
          RandomizedDelaySec = "30m";
        };
      };
    };
  };
}
