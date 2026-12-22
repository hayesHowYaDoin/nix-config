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

      # Inner script that runs inside cage (has Wayland)
      waydroid-inner = pkgs.writeShellScript "waydroid-inner" ''
        APP="$1"
        # Start session and wait for it
        waydroid session start &
        sleep 5
        # Launch the app (this blocks until app closes)
        waydroid app launch "$APP"
        # Stop session when done
        waydroid session stop
      '';

      # Wrapper scripts to launch Waydroid apps via cage (Wayland compositor)
      waydroid-app = pkgs.writeShellScript "waydroid-app" ''
        APP="$1"
        # Run everything inside cage which provides Wayland
        ${pkgs.cage}/bin/cage -s -- ${waydroid-inner} "$APP"
      '';

      waydroid-full = pkgs.writeShellScript "waydroid-full" ''
        ${pkgs.cage}/bin/cage -s -- waydroid show-full-ui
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
