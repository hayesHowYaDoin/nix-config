{hayes, ...}: {
  den.aspects.severian = {
    includes = [hayes.steam];

    nixos = {pkgs, ...}: {
      programs = {
        steam = {
          gamescopeSession.enable = true;
          extraCompatPackages = [pkgs.proton-ge-bin];
        };
        gamemode.enable = true;
        gamescope.enable = true;
      };

      # Streams the desktop and games to Moonlight
      services.sunshine = {
        enable = true;
        package = pkgs.sunshine.override {cudaSupport = true;}; # Encode on the GPU
        openFirewall = true;
        settings.capture = "wlr"; # The default asks what to share each time
      };

      # Some newer games crash or stutter at the default
      boot.kernel.sysctl."vm.max_map_count" = 2147483642;

      environment.systemPackages = with pkgs; [
        appimage-run
        goverlay
        lutris
        mangohud
        umu-launcher
      ];
    };
  };
}
