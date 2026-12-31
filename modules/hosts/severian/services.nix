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
    (samba {
      user = "jordan";
      shares = {
        media.path = "/mnt/d/media";
        documents.path = "/mnt/d/documents";
      };
    })
  ];
}
