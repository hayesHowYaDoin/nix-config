{hayes, ...}: {
  den.aspects.severian = {
    includes = [hayes.steam];

    nixos = {
      lib,
      pkgs,
      ...
    }: let
      hookshot = pkgs.buildFHSEnv (pkgs.appimageTools.defaultFhsEnvArgs
        // {
          name = "hookshot";
          runScript = pkgs.writeShellScript "run-hookshot" ''
            cd "$HOME/Games/Hookshot" && exec ./bin/hookshot "$@"
          '';
        });

      # Otherwise the stream shows the lock screen
      unlock = pkgs.writeShellScript "stream-unlock" ''
        ${pkgs.procps}/bin/pkill -USR1 -x hyprlock || true
      '';
    in {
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
        applications.apps = [
          {
            name = "Desktop";
            image-path = "desktop.png";
          }
          {
            name = "Steam Big Picture";
            image-path = "steam.png";
            detached = ["setsid steam steam://open/bigpicture"];
            prep-cmd = [
              {
                do = "";
                undo = "setsid steam steam://close/bigpicture";
              }
            ];
          }
          {
            name = "Hookshot";
            cmd = lib.getExe hookshot;
            prep-cmd = [
              {
                do = "${unlock}";
                undo = "${pkgs.systemd}/bin/loginctl lock-session";
              }
            ];
          }
        ];
      };

      # Some newer games crash or stutter at the default
      boot.kernel.sysctl."vm.max_map_count" = 2147483642;

      environment.systemPackages =
        [hookshot]
        ++ (with pkgs; [
          appimage-run
          goverlay
          lutris
          mangohud
          umu-launcher
        ]);
    };
  };
}
