{
  hayes.mealie = {exportDir, ...}: {
    nixos = {
      pkgs,
      config,
      ...
    }: let
      mealie-addons = pkgs.fetchurl {
        url = "https://github.com/razziel89/mealie-addons/releases/download/0.7.0/mealie-addons_0.7.0_linux_amd64.tar.gz";
        sha256 = "sha256-fqrX5fYrzpYzB7/6OpWoUgwKXYQj2onmZV0PmSb+iNg=";
      };

      mealie-addons-extracted = pkgs.runCommand "mealie-addons" {} ''
        mkdir -p $out/bin
        tar -xzf ${mealie-addons} -C $out/bin
        chmod +x $out/bin/mealie-addons
      '';
    in {
      sops.secrets.mealie_token = {
        owner = "root";
        mode = "0400";
      };

      services.mealie = {
        enable = true;
        listenAddress = "127.0.0.1";
        port = 9000;
      };

      systemd.services = {
        mealie-addons = {
          description = "Mealie addons - export recipes to various formats";
          after = ["network.target" "mealie.service"];
          wantedBy = ["multi-user.target"];

          path = [pkgs.pandoc];

          environment = {
            MEALIE_BASE_URL = "http://localhost:9000";
            MEALIE_RETRIEVAL_URL = "http://localhost:9000";
            MA_LISTEN_INTERFACE = "127.0.0.1:9001";
            MA_RETRIEVAL_LIMIT = "0";
            MA_STARTUP_GRACE_SECS = "10";
            MA_TIMEOUT_SECS = "300";
          };

          serviceConfig = {
            Type = "simple";
            ExecStart = pkgs.writeShellScript "mealie-addons-start" ''
              export MEALIE_TOKEN=$(cat $CREDENTIALS_DIRECTORY/mealie_token)
              exec ${mealie-addons-extracted}/bin/mealie-addons
            '';
            LoadCredential = "mealie_token:${config.sops.secrets.mealie_token.path}";
            Restart = "on-failure";
            RestartSec = "5s";

            DynamicUser = true;
            PrivateTmp = true;
            NoNewPrivileges = true;
            ProtectSystem = "strict";
            ProtectHome = true;
          };
        };

        mealie-export = {
          description = "Export Mealie recipes to markdown";
          after = ["mealie-addons.service"];
          unitConfig.RequiresMountsFor = [exportDir];
          serviceConfig.Type = "oneshot";
          path = [pkgs.curl];
          script = ''
            mkdir -p ${exportDir}
            cd ${exportDir}
            file=recipes_$(date +%Y%m%d_%H%M%S).md

            # A failed export must not push out a good one
            curl --silent --show-error --fail --output "$file" \
              "http://localhost:9001/book/markdown?orderBy=name&orderDirection=asc"
            ln -sf "$file" recipes_latest.md

            # Keep the newest 30
            ls -t recipes_*_*.md | tail -n +31 | xargs -r rm --
          '';
        };
      };

      systemd.timers.mealie-export = {
        description = "Daily Mealie recipe export timer";
        wantedBy = ["timers.target"];
        timerConfig = {
          OnCalendar = "*-*-* 02:00:00";
          Persistent = true;
        };
      };
    };
  };
}
