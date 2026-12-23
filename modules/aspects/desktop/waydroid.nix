{
  hayes.waydroid = {...}: {
    nixos = {pkgs, ...}: let
      # Fetch APKs at build time
      smarttube-apk = pkgs.fetchurl {
        url = "https://github.com/yuliskov/SmartTube/releases/download/32.99s/SmartTube_stable_32.99_universal.apk";
        sha256 = "sha256-1IjHUuG0SwTcwOVXYD/71FUVhAcJr/hTeG2iDjsDQv8=";
      };

      wholphin-apk = pkgs.fetchurl {
        url = "https://github.com/damontecres/Wholphin/releases/download/v1.1.2/Wholphin.apk";
        sha256 = "sha256-p/uNxBPaE+ov7vq9/VC7Edl2M45Jjsu3Vc3SaH4wSGk=";
      };

      # Wrapper scripts to launch Waydroid apps via weston (nested Wayland on X11)
      waydroid-app = pkgs.writeShellScript "waydroid-app" ''
        APP="$1"
        # Run weston as X11 window, then launch waydroid inside it
        ${pkgs.weston}/bin/weston --backend=x11-backend.so --fullscreen &
        WESTON_PID=$!
        sleep 2

        # Set wayland display for the new weston instance
        export WAYLAND_DISPLAY=wayland-1

        # Start waydroid session
        waydroid session start &
        sleep 5

        # Launch the app
        waydroid app launch "$APP"

        # Cleanup when app exits
        waydroid session stop
        kill $WESTON_PID 2>/dev/null
      '';

      waydroid-full = pkgs.writeShellScript "waydroid-full" ''
        ${pkgs.weston}/bin/weston --backend=x11-backend.so --fullscreen &
        WESTON_PID=$!
        sleep 2

        export WAYLAND_DISPLAY=wayland-1
        waydroid show-full-ui

        kill $WESTON_PID 2>/dev/null
      '';
    in {
      virtualisation.waydroid.enable = true;

      environment.systemPackages = [
        pkgs.waydroid
        pkgs.cage
        pkgs.weston
        (pkgs.writeShellScriptBin "waydroid-app" ''exec ${waydroid-app} "$@"'')
        (pkgs.writeShellScriptBin "waydroid-full" ''exec ${waydroid-full}'')
      ];

      # Initialize waydroid on activation (doesn't need session)
      system.activationScripts.waydroid-init = ''
        if [ ! -d /var/lib/waydroid/images ]; then
          echo "Initializing Waydroid..."
          ${pkgs.waydroid}/bin/waydroid init -s GAPPS || true
        fi
      '';

      # Systemd service to install APKs (runs once after waydroid-container is ready)
      systemd.services.waydroid-app-install = {
        description = "Install Waydroid APKs";
        after = ["waydroid-container.service" "network-online.target"];
        requires = ["waydroid-container.service"];
        wants = ["network-online.target"];
        wantedBy = ["multi-user.target"];

        # Only run if marker file doesn't exist
        unitConfig.ConditionPathExists = "!/var/lib/waydroid/.apps-installed";

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          TimeoutStartSec = "5min";
        };

        path = [pkgs.weston pkgs.waydroid];

        script = ''
          # Wait for container to be fully ready
          sleep 10

          # Create a temporary XDG_RUNTIME_DIR for weston
          export XDG_RUNTIME_DIR=$(mktemp -d)
          trap "rm -rf $XDG_RUNTIME_DIR" EXIT

          # Start headless weston to provide Wayland
          weston --backend=headless &
          WESTON_PID=$!
          sleep 3
          export WAYLAND_DISPLAY=wayland-1

          # Start waydroid session
          waydroid session start &
          sleep 10

          # Install apps
          waydroid app install ${smarttube-apk} || true
          waydroid app install ${wholphin-apk} || true

          # Cleanup
          waydroid session stop || true
          kill $WESTON_PID 2>/dev/null || true

          # Mark as done
          touch /var/lib/waydroid/.apps-installed
        '';
      };
    };
  };
}
