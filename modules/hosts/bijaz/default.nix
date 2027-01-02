{hayes, ...}: {
  den.hosts.x86_64-linux.bijaz.users.jordan = {};

  den.aspects.bijaz.includes = with hayes; [
    i18n
    (nix-gc {})
  ];

  den.aspects.bijaz.provides.jordan.includes = [(hayes.stylix {scheme = "everforest-dark-hard";})];
}
