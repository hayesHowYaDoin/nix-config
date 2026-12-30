{hayes, ...}: {
  den.hosts.x86_64-linux.shevek.users.jordan = {};

  den.aspects.shevek.includes = with hayes; [
    i18n
    (nix-gc {})
    tailscale
    tailscale-ssh
    remote-deploy
  ];
}
