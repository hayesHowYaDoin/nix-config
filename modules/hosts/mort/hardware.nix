{inputs, ...}: {
  den.aspects.mort.nixos = {pkgs, ...}: {
    imports = with inputs.nixos-raspberrypi.nixosModules; [
      raspberry-pi-3.base
      sd-image
    ];

    boot.zfs.forceImportRoot = false;

    environment.systemPackages = [pkgs.libraspberrypi];
  };
}
