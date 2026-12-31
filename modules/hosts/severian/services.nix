{hayes, ...}: {
  den.aspects.severian.includes = with hayes; [
    (vaultwarden {dataDir = "/mnt/d/.services/vaultwarden";})
  ];
}
