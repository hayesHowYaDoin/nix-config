{
  hayes.calibre = {
    libraryPath,
    port ? 8083,
    ...
  }: {
    nixos = {pkgs, ...}: {
      services.calibre-web = {
        enable = true;
        listen.ip = "0.0.0.0";
        listen.port = port;
        options = {
          calibreLibrary = libraryPath;
          enableBookUploading = true;
          enableBookConversion = true;
        };
      };

      systemd.services.calibre-web.unitConfig.RequiresMountsFor = [libraryPath];

      environment.systemPackages = [pkgs.calibre];

      users.groups.users.members = ["calibre-web"];
    };
  };
}
