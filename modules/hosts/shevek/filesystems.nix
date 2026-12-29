{
  inputs,
  self,
  ...
}: let
  inherit (self.lib.disko) esp subvol;
in {
  den.aspects.shevek.nixos = {
    imports = [inputs.disko.nixosModules.disko];

    disko.devices = {
      disk.main = {
        device = "/dev/disk/by-id/nvme-KXG60ZNV256G_KIOXIA_61CC31N2ETM2";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = esp {};
            root = {
              size = "100%";
              content = {
                type = "luks";
                name = "cryptroot";
                settings.allowDiscards = true; # let TRIM reach the SSD
                content = {
                  type = "btrfs";
                  extraArgs = ["-f"]; # force overwrite
                  subvolumes = {
                    "@" = subvol "/";
                    "@home" = subvol "/home";
                    "@nix" = subvol "/nix";
                    "@swap" = {
                      mountpoint = "/.swap";
                      swap.swapfile.size = "8G";
                    };
                  };
                };
              };
            };
          };
        };
      };
    };
  };
}
