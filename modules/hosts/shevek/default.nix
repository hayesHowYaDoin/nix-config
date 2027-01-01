{hayes, ...}: {
  den.hosts.x86_64-linux.shevek.users.jordan = {};

  den.aspects.shevek.includes = with hayes; [
    i18n
    (nix-gc {})
    raspberry-pi-cache
    (remote-builds {
      hostName = "severian";
      hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINhwnOoTz+TEkMR1BR05mdJ1bhcdVVolOvW1DpZpyhA9";
      systems = ["x86_64-linux" "aarch64-linux"];
      maxJobs = 4;
    })
    tailscale
    tailscale-ssh
    remote-deploy
  ];
}
