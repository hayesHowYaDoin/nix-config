{
  # Moves anything malicious to quarantineDir and sends an ntfy alert, which
  # lists where each file came from
  hayes.clamav-scan = {
    scanDirs,
    quarantineDir,
    excludeDirs ? [],
    schedule ? "02:00",
    ...
  }: {
    nixos = {
      config,
      lib,
      pkgs,
      ...
    }: let
      scan = pkgs.writeShellApplication {
        name = "clamav-scan";
        runtimeInputs = with pkgs; [clamav curl];
        text = ''
          status=0
          found=$(clamscan --recursive --infected --no-summary \
            --move=${lib.escapeShellArg quarantineDir} \
            ${lib.concatMapStringsSep " " (dir: lib.escapeShellArg "--exclude-dir=^${lib.escapeRegex dir}(/|$)") ([quarantineDir] ++ excludeDirs)} \
            "$@") || status=$?

          if [ -n "$found" ]; then
            echo "$found"
            curl --silent --show-error --fail --retry 5 --retry-all-errors --output /dev/null \
              --header "Title: ${config.networking.hostName} quarantine" \
              --header "Priority: high" \
              --header "Tags: warning,skull" \
              --data-binary "''${found:0:3500}" \
              "$(cat ${config.sops.secrets.ntfy_torrent_scan_url.path})"
          fi

          # 1 means it found something, and higher means it went wrong
          [ "$status" -le 1 ]
        '';
      };
    in {
      services.clamav.updater.enable = true;
      sops.secrets.ntfy_torrent_scan_url = {};
      environment.systemPackages = [scan];

      systemd.services.clamav-scan = {
        description = "Virus scan of ${lib.concatStringsSep ", " scanDirs}";
        after = ["clamav-freshclam.service"];
        unitConfig.RequiresMountsFor = scanDirs ++ [quarantineDir];

        serviceConfig = {
          Type = "oneshot";
          Nice = 19;
          IOSchedulingClass = "idle";
          ExecStart = "${lib.getExe scan} ${lib.escapeShellArgs scanDirs}";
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
