{inputs, ...}: {
  # Prebuilt Raspberry Pi kernels and firmware
  hayes.raspberry-pi-cache.nixos = {
    imports = [inputs.nixos-raspberrypi.nixosModules.trusted-nix-caches];
  };
}
