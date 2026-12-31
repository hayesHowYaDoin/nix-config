{hayes, ...}: {
  den.aspects.severian = {
    includes = with hayes; [
      network-manager
      tailscale
      tailscale-ssh
      remote-deploy
    ];

    # This was an exit node once, and Tailscale remembers that until told otherwise
    nixos.services.tailscale.extraSetFlags = ["--advertise-exit-node=false"];
  };
}
