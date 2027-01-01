{
  den,
  hayes,
  ...
}: {
  den.hosts.x86_64-linux.severian.users.jordan = {};

  # No nix-gc yet: it would delete the generation from before the move
  den.aspects.severian.includes = [
    den.batteries.hostname
    hayes.binfmt-aarch64
    hayes.i18n
    hayes.raspberry-pi-cache
    hayes.remote-builder
    hayes.sleepless
    hayes.sops
  ];
}
