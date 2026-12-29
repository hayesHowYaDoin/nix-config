{
  hayes.blasphemy-quickshell = {
    # Reports battery state to the bar
    provides.to-hosts.nixos.services.upower.enable = true;

    homeManager = {config, ...}: {
      programs.quickshell = {
        enable = true;
        configs.blasphemy = ./quickshell;
        activeConfig = "blasphemy";
        systemd.enable = true;
      };

      # Restart on palette change
      systemd.user.services.quickshell.Unit.X-Restart-Triggers = [
        "${./quickshell}"
        "${config.xdg.configFile."stylix/palette.json".source}"
      ];
    };
  };
}
