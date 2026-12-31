{
  hayes.tdarr = {
    mediaDir,
    # Owner of the media, so replaced files keep it
    uid,
    gid,
    dataDir ? "/var/lib/tdarr",
    # Worker limits are saved under this name
    nodeName ? "internal",
    port ? 8265,
    gpu ? true,
    timezone ? "America/Denver",
    ...
  }: {
    nixos = {
      systemd.services.podman-tdarr = {
        unitConfig.RequiresMountsFor = [dataDir mediaDir];
        preStart = ''
          install -d -o ${toString uid} -g ${toString gid} ${dataDir}/{server,configs,logs,cache}
        '';
      };

      virtualisation.oci-containers = {
        backend = "podman";
        containers.tdarr = {
          # 2.58.02, pinned so it only updates on purpose
          image = "ghcr.io/haveagitgat/tdarr@sha256:20a5656c4af4854e1877046294f77113f949d27e35940a9a65f231423d063207";
          autoStart = true;

          environment = {
            TZ = timezone;
            PUID = toString uid;
            PGID = toString gid;
            serverIP = "0.0.0.0";
            serverPort = "8266";
            webUIPort = toString port;
            internalNode = "true";
            inContainer = "true";
            ffmpegVersion = "7";
            inherit nodeName;
          };

          # It has no password, and published ports skip the firewall
          ports = ["127.0.0.1:${toString port}:${toString port}"];

          volumes = [
            "${dataDir}/server:/app/server"
            "${dataDir}/configs:/app/configs"
            "${dataDir}/logs:/app/logs"
            "${mediaDir}:/media"
            "${dataDir}/cache:/temp"
          ];

          extraOptions =
            if gpu
            then ["--device=nvidia.com/gpu=all"]
            else [];
        };
      };
    };
  };
}
