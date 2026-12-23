{inputs, ...}: {
  den.aspects.bijaz.nixos = {config, lib, ...}: {
    imports = [
      "${inputs.nixpkgs}/nixos/modules/installer/scan/not-detected.nix"
    ];

    hardware.cpu.intel.updateMicrocode = config.hardware.enableRedistributableFirmware;

    hardware.nvidia = {
      open = lib.mkForce false;
      # GTX 960 is Maxwell: 580 is the last branch that supports it (590+ dropped it)
      package = lib.mkForce config.boot.kernelPackages.nvidiaPackages.legacy_580;
      nvidiaSettings = lib.mkForce false; # Disable GUI (needs gtk2)
    };

    hardware.nvidia-container-toolkit.enable = lib.mkForce false;

    nixpkgs.config.nvidia.acceptLicense = true;
  };
}
