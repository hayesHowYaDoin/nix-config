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

      # Wrapper scripts to launch Waydroid apps via cage (Wayland compositor)
      waydroid-app = pkgs.writeShellScript "waydroid-app" ''
        APP="$1"
        # Start waydroid session if not running
        if ! waydroid status 2>/dev/null | grep -q "Session.*RUNNING"; then
          waydroid session start &
          sleep 3
        fi
        # Launch app in cage (single-window Wayland compositor)
        ${pkgs.cage}/bin/cage -- waydroid app launch "$APP"
      '';

      waydroid-full = pkgs.writeShellScript "waydroid-full" ''
        # Start waydroid session if not running
        if ! waydroid status 2>/dev/null | grep -q "Session.*RUNNING"; then
          waydroid session start &
          sleep 3
        fi
        ${pkgs.cage}/bin/cage -- waydroid show-full-ui
      '';
    in {
      virtualisation.waydroid.enable = true;

      environment.systemPackages = [
        pkgs.waydroid
        pkgs.cage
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
        after = ["waydroid-container.service"];
        requires = ["waydroid-container.service"];
        wantedBy = ["multi-user.target"];

        # Only run if marker file doesn't exist
        unitConfig.ConditionPathExists = "!/var/lib/waydroid/.apps-installed";

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };

        script = ''
          # Wait for container to be fully ready
          sleep 5

          # Start a session in the background
          ${pkgs.waydroid}/bin/waydroid session start &
          SESSION_PID=$!
          sleep 10

          # Install apps
          ${pkgs.waydroid}/bin/waydroid app install ${smarttube-apk} || true
          ${pkgs.waydroid}/bin/waydroid app install ${wholphin-apk} || true

          # Stop the session
          ${pkgs.waydroid}/bin/waydroid session stop || true
          kill $SESSION_PID 2>/dev/null || true

          # Mark as done
          touch /var/lib/waydroid/.apps-installed
        '';
      };
    };
  };
}
