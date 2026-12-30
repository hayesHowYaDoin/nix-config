{hayes, ...}: {
  den.aspects.mort.includes = with hayes; [
    sops
    (nix-gc {})
    network-manager
    tailscale
    tailscale-ssh
    tailscale-exit-node
    ip-forwarding
  ];
}
