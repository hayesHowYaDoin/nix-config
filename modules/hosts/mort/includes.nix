{hayes, ...}: {
  den.aspects.mort.includes = with hayes; [
    sops
    (nix-gc {})
    network-manager
    remote-deploy
    tailscale
    tailscale-ssh
    tailscale-exit-node
    ip-forwarding
  ];
}
