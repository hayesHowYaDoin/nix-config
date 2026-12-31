{hayes, ...}: {
  den.aspects.severian = {
    includes = [
      # Two 12TB drives in btrfs RAID1
      (hayes.storage {
        devices = [
          "/dev/disk/by-id/ata-WDC_WD120EFGX-68CPHN0_WD-B015YWGD"
          "/dev/disk/by-id/ata-WDC_WD120EFGX-68CPHN0_WD-B015XG2D"
        ];
        mountPoint = "/mnt/d";
        user = "jordan";
      })
    ];

    nixos = {
      fileSystems."/" = {
        device = "/dev/disk/by-uuid/b0407a50-9dc2-44aa-b10b-88993b3d34ea";
        fsType = "ext4";
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/E7CC-481C";
        fsType = "vfat";
        options = ["fmask=0077" "dmask=0077"];
      };

      swapDevices = [
        {device = "/dev/disk/by-uuid/c9b66de7-fb0b-48a7-8da3-8127d132b3bc";}
      ];
    };
  };
}
