{inputs, ...}: {
  den.aspects.shevek.nixos = {pkgs, ...}: {
    imports = [inputs.lanzaboote.nixosModules.lanzaboote];

    boot = {
      initrd.availableKernelModules = [
        "xhci_pci"
        "thunderbolt"
        "vmd" # The NVMe drive sits behind Intel VMD
        "ahci"
        "nvme"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      initrd.kernelModules = [];
      kernelModules = ["kvm-intel"];
      extraModulePackages = [];

      loader = {
        systemd-boot.enable = false;
        efi.canTouchEfiVariables = true;
      };

      lanzaboote = {
        enable = true;
        pkiBundle = "/etc/secureboot";
        autoGenerateKeys.enable = true;
      };
    };

    environment.systemPackages = [pkgs.sbctl];
  };
}
