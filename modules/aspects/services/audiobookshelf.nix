{
  hayes.audiobookshelf = {mediaDir, ...}: {
    nixos = {
      services.audiobookshelf = {
        enable = true;
        host = "0.0.0.0";
        port = 13378;
      };

      # Without its drive, a scan would mark every book as missing
      systemd.services.audiobookshelf.unitConfig.RequiresMountsFor = [mediaDir];
    };
  };
}
