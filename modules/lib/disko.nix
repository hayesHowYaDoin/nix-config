_: {
  flake.lib.disko = {
    esp = {size ? "1G"}: {
      inherit size;
      type = "EF00";
      content = {
        type = "filesystem";
        format = "vfat";
        mountpoint = "/boot";
        mountOptions = ["fmask=0077" "dmask=0077"];
      };
    };

    subvol = mountpoint: {
      inherit mountpoint;
      mountOptions = ["compress=zstd" "noatime"];
    };
  };
}
