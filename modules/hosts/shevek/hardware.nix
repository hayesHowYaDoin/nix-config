{hayes, inputs, ...}: {
  den.aspects.shevek = {
    includes = with hayes; [
      audio
      bluetooth
    ];

    nixos = {config, ...}: {
      imports = [
        "${inputs.nixpkgs}/nixos/modules/installer/scan/not-detected.nix"
      ];

      hardware.cpu.intel.updateMicrocode = config.hardware.enableRedistributableFirmware;

      # Firmware updates, installed by hand with fwupdmgr
      services.fwupd.enable = true;

      # Raises the firmware's 25 W limit on sustained CPU power
      services.thermald.enable = true;
    };
  };
}
