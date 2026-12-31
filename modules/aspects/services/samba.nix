{
  hayes.samba = {
    user,
    shares,
    workgroup ? "WORKGROUP",
    serverString ? null,
    guestAccess ? true,
    ...
  }: {
    nixos = {config, ...}: {
      services.samba = {
        enable = true;
        # Guests need no password, so only the tailnet gets in: its interface is trusted
        openFirewall = false;
        nmbd.enable = false; # Announces the server on the local network

        settings =
          {
            global =
              {
                inherit workgroup;
                "server string" =
                  if serverString != null
                  then serverString
                  else "${config.networking.hostName} Storage Server";
                "netbios name" = config.networking.hostName;

                "socket options" = "TCP_NODELAY IPTOS_LOWDELAY SO_RCVBUF=131072 SO_SNDBUF=131072";
                "read raw" = "yes";
                "write raw" = "yes";
                "max xmit" = 65535;
                "dead time" = 15;
                "getwd cache" = "yes";

                "fruit:metadata" = "stream";
                "fruit:model" = "MacSamba";
                "fruit:posix_rename" = "yes";
                "fruit:veto_appledouble" = "no";
                "fruit:nfs_aces" = "no";
                "fruit:wipe_intentionally_left_blank_rfork" = "yes";
                "fruit:delete_empty_adfiles" = "yes";

                "log file" = "/var/log/samba/log.%m";
                "max log size" = 50;
                "log level" = 1;
              }
              // (
                if guestAccess
                then {
                  security = "user";
                  "map to guest" = "bad user";
                  "guest account" = "nobody";
                }
                else {
                  security = "user";
                }
              );
          }
          // (builtins.mapAttrs (name: share: {
              path = share.path;
              browseable = "yes";
              "read only" = "no";
              "guest ok" =
                if guestAccess
                then "yes"
                else "no";
              "guest only" =
                if guestAccess
                then "yes"
                else "no";
              "create mask" = "0775";
              "directory mask" = "0775";
              "force user" = user;
              "force group" = "users";
              "vfs objects" = "fruit streams_xattr";
              comment = share.comment or "${config.networking.hostName} ${name}";
            })
            shares);
      };

      # Without their drive the shares would be empty, and take new files on the wrong disk
      systemd.services.samba-smbd.unitConfig.RequiresMountsFor =
        map (share: share.path) (builtins.attrValues shares);
    };
  };
}
