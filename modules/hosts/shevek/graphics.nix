{hayes, ...}: {
  den.aspects.shevek = {
    includes = [hayes.nvidia];

    # Intel runs the desktop. Use the T1200 with `nvidia-offload <app>`.
    nixos = {lib, ...}: {
      hardware.nvidia = {
        prime = {
          offload = {
            enable = true;
            enableOffloadCmd = true;
          };
          intelBusId = "PCI:0:2:0";
          nvidiaBusId = "PCI:1:0:0";
        };

        # Lets the T1200 power off when nothing is using it
        powerManagement.finegrained = lib.mkForce true;
      };

      hardware.nvidia-container-toolkit.enable = lib.mkForce false;
    };
  };
}
