{inputs, ...}: {
  den.hosts.aarch64-linux.mort = {
    users.jordan = {};
    instantiate = inputs.nixos-raspberrypi.lib.nixosSystem;
  };
}
