{
  hayes.radarr.nixos = {pkgs, ...}: {
    users.groups.media = {};

    services.radarr = {
      enable = true;
      openFirewall = true;
      group = "media";
    };

    environment.systemPackages = [pkgs.radarr];
  };
}
