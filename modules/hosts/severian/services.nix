{hayes, ...}: {
  den.aspects.severian.includes = with hayes; [
    (vaultwarden {dataDir = "/mnt/d/.services/vaultwarden";})
    (tailscale-serve {
      name = "vaultwarden";
      port = 8222;
    })
    (immich {mediaLocation = "/mnt/d/media/pictures";})
    # TODO: its public link (tailscale-funnel, port 8096) returns with the severian name
    (jellyfin {mediaDir = "/mnt/d/media";})
    (samba {
      user = "jordan";
      shares = {
        media.path = "/mnt/d/media";
        documents.path = "/mnt/d/documents";
      };
    })
  ];
}
