{hayes, ...}: {
  den.hosts.x86_64-linux.bijaz.users.jordan = {
    includes = [
      (hayes.pegasus {})
    ];
  };

  den.aspects.bijaz.includes = with hayes; [
    i18n
  ];
}
