{hayes, ...}: {
  den.aspects.severian.includes = with hayes; [
    (vaultwarden {dataDir = "/mnt/d/.services/vaultwarden";})
    (samba {
      user = "jordan";
      shares = {
        media.path = "/mnt/d/media";
        documents.path = "/mnt/d/documents";
      };
    })
  ];
}
