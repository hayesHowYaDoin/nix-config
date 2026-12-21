{inputs, ...}: {
  den.aspects.bijaz.nixos = {pkgs, ...}: {
    imports = [inputs.lanzaboote.nixosModules.lanzaboote];

    boot = {
      initrd.availableKernelModules = [
        "xhci_pci"
        "ahci"
        "nvme"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      initrd.kernelModules = [];
      kernelModules = ["kvm-intel"];
      extraModulePackages = [];

      # Lanzaboote replaces systemd-boot for Secure Boot
      loader = {
        systemd-boot.enable = false;
        efi.canTouchEfiVariables = true;
      };

      lanzaboote = {
        enable = true;
        pkiBundle = "/etc/secureboot";
      };
    };

    # sbctl for managing Secure Boot keys
    environment.systemPackages = [pkgs.sbctl];
  };
}
