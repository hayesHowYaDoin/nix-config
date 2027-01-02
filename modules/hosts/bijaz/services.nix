{hayes, ...}: {
  den.aspects.bijaz.includes = with hayes; [
    nvidia
    steam
    moonlight
    tailscale
    tailscale-ssh
    remote-deploy
    (sddm {
      autoLoginUser = "jordan";
      defaultSession = "steam-big-picture";
    })
    bluetooth
    uptime-kuma
    budgetviz
    jellyseerr
  ];

  den.aspects.bijaz.nixos = {config, lib, pkgs, ...}: let
    steam-bigpicture = pkgs.writeShellScript "steam-bigpicture" ''
      # Steam paints its UI on the CPU here (GPU web views render black), and 4K
      # is too much for that. Set before launch: Big Picture sizes itself once.
      ${lib.getExe pkgs.xrandr} --output HDMI-0 --mode 1920x1080 --rate 60 || true

      # Without a window manager, launched games never get keyboard focus
      ${pkgs.openbox}/bin/openbox &

      exec ${config.programs.steam.package}/bin/steam -bigpicture
    '';
    steam-bigpicture-session = (pkgs.writeTextDir "share/xsessions/steam-big-picture.desktop" ''
[Desktop Entry]
Name=Steam Big Picture
Comment=Steam in Big Picture Mode
Exec=${steam-bigpicture}
Type=Application
DesktopNames=Steam
    '').overrideAttrs (_: {
      passthru.providedSessions = ["steam-big-picture"];
    });
    hookshot-stream = pkgs.writeShellScript "hookshot-stream" ''
      # Steam's own libraries can break Moonlight
      unset LD_LIBRARY_PATH LD_PRELOAD
      exec ${lib.getExe pkgs.moonlight-qt} stream severian Hookshot --quit-after
    '';
  in {
    services.xserver.enable = true;
    # The Wayland greeter can still hold the GPU when the X11 session starts,
    # which kills the login ("Failed to acquire modesetting permission")
    services.displayManager.sddm.wayland.enable = lib.mkForce false;
    services.displayManager.sessionPackages = [steam-bigpicture-session];

    environment.systemPackages = [
      (pkgs.makeDesktopItem {
        name = "hookshot-stream";
        desktopName = "Hookshot";
        exec = "${hookshot-stream}";
        categories = ["Game"];
      })
    ];

    # Prefer the TV over the motherboard's optical output, which otherwise wins
    services.pipewire.wireplumber.extraConfig."51-prefer-hdmi"."monitor.alsa.rules" = [
      {
        matches = [{"node.name" = "~alsa_output.pci-0000_03_00.1.*";}];
        actions.update-props = {
          "priority.session" = 2000;
          "priority.driver" = 2000;
        };
      }
    ];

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
