{
  den,
  hayes,
  ...
}: {
  # TODO: drop `classes` when the desktop moves over. Until then the old
  # standalone Home Manager setup still owns jordan's dotfiles.
  den.hosts.x86_64-linux.severian.users.jordan.classes = [];

  # No nix-gc yet: it would delete the generation from before the move
  den.aspects.severian.includes = [
    den.batteries.hostname
    hayes.i18n
    hayes.sleepless
    hayes.sops
  ];
}
