{
  hayes.quickshell.homeManager = {config, ...}: {
    programs.quickshell = {
      enable = true;
      configs.blasphemy = ./blasphemy;
      activeConfig = "blasphemy";
      systemd.enable = true;
    };

    # Restart on pallette change
    systemd.user.services.quickshell.Unit.X-Restart-Triggers = [
      "${./blasphemy}"
      "${config.xdg.configFile."stylix/palette.json".source}"
    ];
  };
}
