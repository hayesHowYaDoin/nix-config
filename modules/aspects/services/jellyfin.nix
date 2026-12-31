{
  hayes.jellyfin = {mediaDir, ...}: {
    nixos = {pkgs, ...}: {
      services.jellyfin.enable = true;
      environment.systemPackages = [
        pkgs.jellyfin
        pkgs.jellyfin-web
        pkgs.jellyfin-ffmpeg
      ];

      # Saves subtitles and artwork next to the media
      users.groups.users.members = ["jellyfin"];

      # Without its drive, a scan would take every movie and show for deleted
      systemd.services.jellyfin.unitConfig.RequiresMountsFor = [mediaDir];
    };
  };
}
