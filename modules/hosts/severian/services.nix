{hayes, ...}: {
  den.aspects.severian.includes = with hayes; [
    (vaultwarden {dataDir = "/mnt/d/.services/vaultwarden";})
    (tailscale-serve {
      name = "vaultwarden";
      port = 8222;
    })
    (immich {mediaLocation = "/mnt/d/media/pictures";})
    # TODO: public links return with the severian name, as tailscale-funnel:
    # jellyfin (port 8096) and audiobookshelf (port 13378, httpsPort 10000)
    (jellyfin {mediaDir = "/mnt/d/media";})
    (audiobookshelf {mediaDir = "/mnt/d/media/audiobooks";})
    (samba {
      user = "jordan";
      shares = {
        media.path = "/mnt/d/media";
        documents.path = "/mnt/d/documents";
      };
    })
  ];
}
