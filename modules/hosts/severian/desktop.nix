{hayes, ...}: {
  den.aspects.severian = {
    includes = with hayes; [
      audio
      bluetooth
      # Sunshine can only stream a desktop that's logged in
      (sddm {autoLoginUser = "jordan";})
    ];

    # Home-manager config only reaches a user through that user's own includes
    provides.jordan = {
      includes = with hayes; [
        blasphemy
        (stylix {scheme = "gruvbox-dark-medium";})
        (hyprland-monitors {})
      ];

      homeManager = {pkgs, ...}: {
        # Controllers don't count as activity, so games would get locked
        wayland.windowManager.hyprland.extraConfig = ''
          hl.window_rule({
            name = "stay-awake-in-fullscreen",
            match = { class = ".*" },
            idle_inhibit = "fullscreen",
          })
        '';

        home.packages = with pkgs; [
          anki
          bitwarden-desktop
          brave
          cachix
          discord
          dolphin-emu
          freecad
          kicad
          mpv
          obsidian
          pavucontrol
          spotify
        ];
      };
    };
  };
}
