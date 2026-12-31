{hayes, ...}: {
  den.aspects.severian.includes = with hayes; [
    (vaultwarden {dataDir = "/mnt/d/.services/vaultwarden";})
    (immich {mediaLocation = "/mnt/d/media/pictures";})
    (samba {
      user = "jordan";
      shares = {
        media.path = "/mnt/d/media";
        documents.path = "/mnt/d/documents";
      };
    })
  ];
}
