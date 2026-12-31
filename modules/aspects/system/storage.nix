{
  hayes.storage = {
    devices,
    mountPoint,
    user,
    fsType ? "btrfs",
    subvolumes ? ["media" ".services" "documents"],
    plainDirs ? [".quarantine" ".snapshots" "torrents"],
    mountOptions ? [
      "compress=zstd:3"
      "space_cache=v2"
      "noatime"
      "commit=120"
      "nofail"
      "x-systemd.device-timeout=10"
      "x-systemd.automount"
    ],
    smartMailRecipient ? null,
    ...
  }: {
    nixos = {pkgs, ...}: {
      fileSystems.${mountPoint} = {
        # For btrfs RAID, mount using any single member; kernel finds the rest.
        device = builtins.head devices;
        inherit fsType;
        options = mountOptions;
      };

      environment.systemPackages = with pkgs; [
        btrfs-progs
        btrbk
      ];

      # Only creates what's missing. Ownership of existing files is left alone:
      # Immich and the other services keep their own.
      system.activationScripts.storage-setup = {
        text = ''
          mkdir -p ${mountPoint}

          if mountpoint -q ${mountPoint}; then
            ${builtins.concatStringsSep "\n" (map (d: ''
                if [ ! -e "${mountPoint}/${d}" ]; then
                  install -d -o ${user} -g users -m 775 "${mountPoint}/${d}"
                fi
              '')
              plainDirs)}

            ${builtins.concatStringsSep "\n" (map (sv: ''
                if [ ! -e "${mountPoint}/${sv}" ]; then
                  echo "Creating btrfs subvolume: ${mountPoint}/${sv}"
                  ${pkgs.btrfs-progs}/bin/btrfs subvolume create "${mountPoint}/${sv}"
                  ${
                  if sv == ".services"
                  then ""
                  else ''chown ${user}:users "${mountPoint}/${sv}" && chmod 775 "${mountPoint}/${sv}"''
                }
                fi
              '')
              subvolumes)}
          fi
        '';
        deps = ["users" "groups"];
      };

      systemd.services.btrfs-scrub = {
        description = "btrfs filesystem scrub for data integrity";

        script = ''
          echo "Starting btrfs scrub on ${mountPoint}" | \
            ${pkgs.systemd}/bin/systemd-cat -t btrfs-scrub -p info

          ${pkgs.btrfs-progs}/bin/btrfs scrub start -B ${mountPoint}

          ${pkgs.btrfs-progs}/bin/btrfs scrub status ${mountPoint} | \
            ${pkgs.systemd}/bin/systemd-cat -t btrfs-scrub -p info
        '';

        serviceConfig = {
          Type = "oneshot";
          User = "root";
          Nice = 19;
          IOSchedulingClass = "idle";
        };
      };

      systemd.timers.btrfs-scrub = {
        description = "Monthly btrfs scrubbing schedule";
        wantedBy = ["timers.target"];

        timerConfig = {
          OnCalendar = "monthly";
          Persistent = true;
          RandomizedDelaySec = "1h";
        };
      };

      services.smartd = {
        enable = true;
        devices = map (dev: {
          device = dev;
          options = "-a -o on -S on -s (S/../.././02|L/../../7/04)";
        }) devices;

        notifications = {
          wall.enable = true;
          mail = pkgs.lib.mkIf (smartMailRecipient != null) {
            enable = true;
            recipient = smartMailRecipient;
          };
        };
      };

      services.btrbk = {
        niceness = 19;
        ioSchedulingClass = "idle";

        instances.media-storage = {
          onCalendar = "03:00";
          settings = {
            timestamp_format = "long";
            snapshot_create = "onchange";
            snapshot_preserve_min = "7d";
            snapshot_preserve = "7d 4w 12m";
            volume.${mountPoint} = {
              snapshot_dir = "${mountPoint}/.snapshots";
              subvolume = builtins.listToAttrs (map (sv: {
                  name = sv;
                  value = {};
                })
                subvolumes);
            };
          };
        };
      };
    };
  };
}
