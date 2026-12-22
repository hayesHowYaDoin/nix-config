{
  hayes.pegasus = {
    jellyfinServer ? null,
    ...
  }: {
    nixos = {pkgs, ...}: let
      # Script that runs openbox with pegasus as the main application
      pegasus-launcher = pkgs.writeShellScript "pegasus-session" ''
        # Start openbox in the background as window manager
        ${pkgs.openbox}/bin/openbox &

        # Run pegasus (will restart if it exits)
        while true; do
          ${pkgs.pegasus-frontend}/bin/pegasus-fe
          # If pegasus exits cleanly (user chose quit), break the loop
          if [ $? -eq 0 ]; then
            break
          fi
          sleep 1
        done

        # Kill openbox when done
        pkill openbox
      '';

      # X11 session that launches Pegasus with openbox
      pegasus-session = (pkgs.writeTextDir "share/xsessions/pegasus.desktop" ''
[Desktop Entry]
Name=Pegasus
Comment=Pegasus Frontend Game Launcher
Exec=${pegasus-launcher}
Type=Application
DesktopNames=Pegasus
      '').overrideAttrs (_: {
        passthru.providedSessions = ["pegasus"];
      });
    in {
      services.xserver.enable = true;

      environment.systemPackages = [
        pkgs.pegasus-frontend
        pkgs.jellyfin-media-player
        pkgs.freetube
        pkgs.openbox
      ];

      # Register session with display manager
      services.displayManager.sessionPackages = [pegasus-session];

      # Jellyfin server configuration (for reference in setup)
      environment.variables = pkgs.lib.mkIf (jellyfinServer != null) {
        JELLYFIN_SERVER = jellyfinServer;
      };

      # CEC support (TV remote over HDMI)
      services.udev.packages = [pkgs.libcec];
    };

    # Home-manager config for Pegasus metadata
    homeManager = {...}: {
      xdg.configFile."pegasus-frontend/settings.txt".text = ''
        general.fullscreen: true
        general.input-mouse-support: false
      '';

      xdg.configFile."pegasus-frontend/metafiles/apps.metadata.pegasus.txt".text = ''
        collection: Apps
        shortname: apps
        launch: {file.path}

        game: Steam
        file: /run/current-system/sw/bin/steam
        launch: /run/current-system/sw/bin/steam -bigpicture
        description: Steam gaming platform

        game: Jellyfin
        file: /run/current-system/sw/bin/waydroid-app
        launch: /run/current-system/sw/bin/waydroid-app com.github.damontecres.wholphin
        description: Wholphin - Jellyfin for Android TV

        game: YouTube
        file: /run/current-system/sw/bin/waydroid-app
        launch: /run/current-system/sw/bin/waydroid-app com.liskovsoft.smarttubetv
        description: SmartTube - YouTube for Android TV
      '';
    };
  };
}
