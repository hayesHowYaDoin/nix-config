{hayes, ...}: let
  on = host: map (service: {inherit host;} // service);
in {
  den.aspects.bijaz.includes = [
    (hayes.dashboard {
      tailnetDomain = "zeedonk-eagle.ts.net";

      services = {
        Media =
          on "sevarian" [
            {
              name = "Audiobookshelf";
              port = 13378;
              icon = "audiobookshelf.png";
              description = "Audiobook & podcast server";
            }
            {
              name = "Calibre";
              port = 8083;
              icon = "calibre.png";
              description = "Ebook library server";
            }
            {
              name = "Immich";
              port = 2283;
              icon = "immich.png";
              description = "Photo & video management";
            }
            {
              name = "Jellyfin";
              port = 8096;
              icon = "jellyfin.png";
              description = "Media streaming server";
            }
            {
              name = "RoMM";
              port = 9002;
              scheme = "https";
              useTailnet = true;
              icon = "romm.png";
              description = "ROM manager";
            }
          ]
          ++ on "bijaz" [
            {
              name = "Jellyseerr";
              port = 5055;
              icon = "jellyseerr.png";
              description = "Media request management";
            }
          ];

        "Arr!" =
          on "blackbart" [
            {
              name = "Prowlarr";
              port = 9696;
              icon = "prowlarr.png";
              description = "Indexer manager";
            }
            {
              name = "Radarr";
              port = 7878;
              icon = "radarr.png";
              description = "Movie manager";
            }
            {
              name = "Sonarr";
              port = 8989;
              icon = "sonarr.png";
              description = "TV show manager";
            }
            {
              name = "qBittorrent";
              port = 8080;
              icon = "qbittorrent.png";
              description = "Torrent client";
            }
          ]
          ++ on "sevarian" [
            {
              name = "Tdarr";
              port = 8265;
              scheme = "https";
              useTailnet = true;
              icon = "tdarr.png";
              description = "Media transcoding";
            }
          ];

        Security =
          on "bijaz" [
            {
              name = "Uptime Kuma";
              port = 3001;
              icon = "uptime-kuma.png";
              description = "Uptime monitoring & status";
            }
          ]
          ++ on "sevarian" [
            {
              name = "Vaultwarden";
              port = 8222;
              scheme = "https";
              useTailnet = true;
              icon = "vaultwarden.png";
              description = "Password manager";
            }
          ];

        Home =
          on "sevarian" [
            {
              name = "Home Assistant";
              port = 8123;
              icon = "home-assistant.png";
              description = "Home automation platform";
            }
            {
              name = "Mealie";
              port = 9000;
              icon = "mealie.png";
              description = "Recipe manager & meal planner";
            }
          ]
          ++ on "bijaz" [
            {
              name = "BudgetViz";
              port = 5173;
              icon = "si-lottiefiles";
              description = "Budget visualization tool";
            }
          ];
      };
    })
  ];

  den.aspects.bijaz.nixos.networking.firewall.allowedTCPPorts = [3000];
}
