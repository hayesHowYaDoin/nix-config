{
  inputs,
  self,
  ...
}: let
  inherit (self.lib.disko) esp subvol;
in {
  den.aspects.bijaz.nixos = {
    imports = [inputs.disko.nixosModules.disko];

    # Disko declarative disk layout with btrfs
    disko.devices = {
      disk.main = {
        device = "/dev/disk/by-id/ata-Samsung_SSD_870_EVO_1TB_S75BNL0X512944A";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = esp {size = "512M";};
            root = {
              size = "100%";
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
}
