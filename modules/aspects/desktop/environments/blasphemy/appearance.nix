{
  hayes.blasphemy-appearance.homeManager = {config, ...}: let
    inherit (config.stylix) cursor;
  in {
    wayland.windowManager.hyprland.settings = {
      env = [
        {_args = ["XCURSOR_THEME" cursor.name];}
        {_args = ["XCURSOR_SIZE" (toString cursor.size)];}
      ];

      config = {
        general = {
          gaps_in = 5;
          gaps_out = 20;
          border_size = 2;
          allow_tearing = false;
        };

        decoration = {
          rounding = 10;
          active_opacity = 1.0;
          inactive_opacity = 0.95;
          blur = {
            enabled = true;
            size = 6;
            passes = 2;
            new_optimizations = true;
            ignore_opacity = true;
          };
          shadow = {
            enabled = true;
            range = 8;
            render_power = 2;
          };
        };

        misc = {
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          force_default_wallpaper = 0;
        };
      };
    };
  };
}
