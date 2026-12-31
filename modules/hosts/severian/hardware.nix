{
  hayes,
  inputs,
  ...
}: {
  den.aspects.severian = {
    includes = [hayes.nvidia];

    nixos = {config, ...}: {
      imports = [
        "${inputs.nixpkgs}/nixos/modules/installer/scan/not-detected.nix" # Wi-Fi firmware
      ];

      hardware.cpu.intel.updateMicrocode = config.hardware.enableRedistributableFirmware;
    };
  };
}
