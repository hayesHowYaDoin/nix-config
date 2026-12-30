{hayes, ...}: {
  den.aspects.shevek = {
    includes = with hayes; [
      (sddm {})
    ];

    # Home-manager config only reaches a user through that user's own includes
    provides.jordan = {
      includes = with hayes; [
        blasphemy
        fingerprint
        (hyprland-monitors {
          monitors = [
            # Built-in panel
            {
              output = "eDP-1";
              mode = "1920x1080@60.02";
              position = "0x0";
              scale = 1;
            }
            # Anything plugged in
            {
              output = "";
              mode = "preferred";
              position = "auto";
              scale = 1;
            }
          ];
        })
      ];

      homeManager = {pkgs, ...}: {
        home.packages = with pkgs; [
          anki
          brave
          obsidian
          spotify
        ];
      };
    };
  };
}
