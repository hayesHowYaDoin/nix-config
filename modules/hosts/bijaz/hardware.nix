{inputs, ...}: {
  den.aspects.bijaz.nixos = {config, lib, ...}: {
    imports = [
      "${inputs.nixpkgs}/nixos/modules/installer/scan/not-detected.nix"
    ];

    hardware.cpu.intel.updateMicrocode = config.hardware.enableRedistributableFirmware;

    hardware.nvidia = {
      open = lib.mkForce false;
      package = lib.mkForce config.boot.kernelPackages.nvidiaPackages.legacy_470;
      nvidiaSettings = lib.mkForce false; # Disable GUI (needs gtk2)
    };

    hardware.nvidia-container-toolkit.enable = lib.mkForce false;

    nixpkgs.config.nvidia.acceptLicense = true;
  };
}
