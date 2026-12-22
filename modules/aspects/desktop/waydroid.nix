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

      # Initialize waydroid and install APKs on activation
      system.activationScripts.waydroid-setup = ''
        # Initialize waydroid if not already done
        if [ ! -d /var/lib/waydroid/images ]; then
          echo "Initializing Waydroid..."
          ${pkgs.waydroid}/bin/waydroid init -s GAPPS || true
        fi

        # Install APKs if waydroid is initialized
        if [ -d /var/lib/waydroid/images ]; then
          echo "Installing Waydroid apps..."
          ${pkgs.waydroid}/bin/waydroid app install ${smarttube-apk} 2>/dev/null || true
          ${pkgs.waydroid}/bin/waydroid app install ${wholphin-apk} 2>/dev/null || true
        fi
      '';
    };
  };
}
