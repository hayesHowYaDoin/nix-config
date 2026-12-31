{hayes, ...}: {
  den.aspects.blackbart.includes = with hayes; [
    (qbittorrent {
      downloadsDir = "/var/lib/media-pipeline/downloads";
      incompleteDir = "/var/lib/media-pipeline/incomplete";
    })
    (prowlarr {})
    radarr
    sonarr
    (torrent-scan {
      interval = "1min";
      quarantineRetentionDays = 7;
    })
    (ntfy {})
    (tailscale-serve {
      name = "ntfy";
      port = 8585;
    })
  ];
}
