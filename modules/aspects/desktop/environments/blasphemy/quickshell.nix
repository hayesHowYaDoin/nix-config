{
  hayes.blasphemy-quickshell = {
    provides.to-hosts.nixos.services = {
      upower.enable = true; # Reports battery state
      power-profiles-daemon.enable = true; # Switches power modes
    };

    homeManager = {config, ...}: {
      programs.quickshell = {
        enable = true;
        configs.blasphemy = ./quickshell;
        activeConfig = "blasphemy";
        systemd.enable = true;
      };

      wayland.windowManager.hyprland.extraConfig = ''
        hl.bind("SUPER + A", hl.dsp.exec_cmd("quickshell --config blasphemy ipc call island toggleControls"))
        hl.bind("SUPER + C", hl.dsp.exec_cmd("quickshell --config blasphemy ipc call island toggleClipboard"))
      '';

      # Restart on palette change
      systemd.user.services.quickshell.Unit.X-Restart-Triggers = [
        "${./quickshell}"
        "${config.xdg.configFile."stylix/palette.json".source}"
      ];
    };
  };
}
