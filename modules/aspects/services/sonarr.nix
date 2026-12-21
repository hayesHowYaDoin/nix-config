{
  hayes.sonarr.nixos = {pkgs, ...}: {
    users.groups.media = {};

    services.sonarr = {
      enable = true;
      openFirewall = true;
      group = "media";
    };

    environment.systemPackages = [pkgs.sonarr];
  };
}
