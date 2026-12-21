{
  hayes.kodi = {
    jellyfinServer ? null,
    ...
  }: {
    nixos = {pkgs, ...}: let
      kodiPkgs = pkgs.kodi-wayland.withPackages (kp: with kp; [
        jellyfin
        joystick
        inputstream-adaptive
        youtube
        bluetooth-manager
        steam-launcher
        steam-controller
      ]);

      # Wrap Kodi in FHS environment so addons find standard paths
      kodi-fhs = pkgs.buildFHSEnv {
        name = "kodi";
        targetPkgs = p: [
          kodiPkgs
          p.steam
          p.xdotool
          p.wmctrl
          p.bash
          p.coreutils
          p.procps
          p.gnugrep
        ];
        runScript = "${kodiPkgs}/bin/kodi";
      };

      # Create a desktop session package that launches FHS-wrapped Kodi
      kodi-fhs-session = pkgs.writeTextDir "share/xsessions/kodi-fhs.desktop" ''
[Desktop Entry]
Name=Kodi (FHS)
Comment=Kodi Media Center with FHS compatibility
Exec=${kodi-fhs}/bin/kodi --standalone
Type=Application
DesktopNames=Kodi
      '';
    in {
      services.xserver.enable = true;

      environment.systemPackages = [
        kodi-fhs
        pkgs.xdotool
        pkgs.wmctrl
      ];

      # Register our FHS session with the display manager
      services.displayManager.sessionPackages = [kodi-fhs-session];

      # Still enable the base kodi desktop manager for dependencies
      services.xserver.desktopManager.kodi = {
        enable = true;
        package = kodiPkgs;
      };

      # Kodi web remote (Kore app)
      networking.firewall.allowedTCPPorts = [8080];

      # CEC support (TV remote over HDMI)
      services.udev.packages = [pkgs.libcec];
    };
  };
}
