{hayes, ...}: {
  den.aspects.severian.includes = with hayes; [
    (vaultwarden {dataDir = "/mnt/d/.services/vaultwarden";})
    (tailscale-serve {
      name = "vaultwarden";
      port = 8222;
    })
    (immich {mediaLocation = "/mnt/d/media/pictures";})
    # TODO: public links return with the severian name, as tailscale-funnel:
    # jellyfin (port 8096), audiobookshelf (port 13378, httpsPort 10000)
    # and calibre (port 8083, httpsPort 8443)
    (jellyfin {mediaDir = "/mnt/d/media";})
    (audiobookshelf {mediaDir = "/mnt/d/media/audiobooks";})
    (calibre {libraryPath = "/mnt/d/media/books";})
    podman
    romm
    (tailscale-serve {
      name = "romm";
      port = 9002;
    })
    (tdarr {
      mediaDir = "/mnt/d/media";
      dataDir = "/mnt/d/.services/tdarr";
      uid = 1000; # jordan
      gid = 100; # users
      nodeName = "sevarian-internal";
    })
    (tailscale-serve {
      name = "tdarr";
      port = 8265;
    })
    (mealie {exportDir = "/mnt/d/documents/recipes/mealie-exports";})
    (tailscale-serve {
      name = "mealie";
      port = 9000;
    })
    (clamav-scan {
      scanDirs = ["/mnt/d"];
      quarantineDir = "/mnt/d/.quarantine";
      excludeDirs = ["/mnt/d/.snapshots"]; # Copies of the same files
    })
    (samba {
      user = "jordan";
      shares = {
        media.path = "/mnt/d/media";
        documents.path = "/mnt/d/documents";
      };
    })
  ];
}
