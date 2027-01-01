{
  # Enables emulated aarch64 builds
  hayes.binfmt-aarch64.nixos = {
    boot.binfmt.emulatedSystems = ["aarch64-linux"];
  };
}
