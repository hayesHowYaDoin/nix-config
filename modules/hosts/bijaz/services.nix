{hayes, ...}: {
  den.aspects.bijaz.includes = with hayes; [
    nvidia
    steam
    moonlight
    tailscale
    (sddm {
      autoLoginUser = "jordan";
      defaultSession = "steam-big-picture";
    })
    bluetooth
    (btrbk {})
  ];

  den.aspects.bijaz.nixos = {pkgs, ...}: let
    steam-bigpicture-session = (pkgs.writeTextDir "share/xsessions/steam-big-picture.desktop" ''
[Desktop Entry]
Name=Steam Big Picture
Comment=Steam in Big Picture Mode
Exec=${pkgs.steam}/bin/steam -bigpicture
Type=Application
DesktopNames=Steam
    '').overrideAttrs (_: {
      passthru.providedSessions = ["steam-big-picture"];
    });
  in {
    services.xserver.enable = true;
    services.displayManager.sessionPackages = [steam-bigpicture-session];

    # Disable Copy-on-Write for Steam to prevent fragmentation of large game files
    systemd.tmpfiles.rules = [
      # Create Steam directories with CoW disabled (+C attribute)
      "d /home/jordan/.local/share/Steam 0755 jordan users -"
      "h /home/jordan/.local/share/Steam - - - - +C"
      # Also for Proton/Wine prefixes
      "d /home/jordan/.local/share/Steam/steamapps/compatdata 0755 jordan users -"
      "h /home/jordan/.local/share/Steam/steamapps/compatdata - - - - +C"
    ];

    # Allow users to reboot/shutdown without password
    security.polkit.extraConfig = ''
      polkit.addRule(function(action, subject) {
        if ((action.id == "org.freedesktop.login1.reboot" ||
             action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
             action.id == "org.freedesktop.login1.power-off" ||
             action.id == "org.freedesktop.login1.power-off-multiple-sessions" ||
             action.id == "org.freedesktop.login1.suspend" ||
             action.id == "org.freedesktop.login1.hibernate") &&
            subject.isInGroup("users")) {
          return polkit.Result.YES;
        }
      });
    '';
  };
}
