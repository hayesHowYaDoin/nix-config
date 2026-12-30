{
  hayes.blasphemy-quickshell = {
    provides.to-hosts.nixos.services = {
      upower.enable = true; # Reports battery state
      power-profiles-daemon.enable = true; # Switches power modes
    };

    homeManager = {
      config,
      pkgs,
      ...
    }: {
      home.packages = [pkgs.hyprsunset]; # Run by the night light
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

      # Restart when the island, colours or fonts change
      systemd.user.services.quickshell.Unit.X-Restart-Triggers = [
        "${./quickshell}"
        "${config.xdg.configFile."stylix/palette.json".source}"
        "${config.xdg.configFile."fontconfig/conf.d/52-hm-default-fonts.conf".source}"
      ];
    };
  };
}
