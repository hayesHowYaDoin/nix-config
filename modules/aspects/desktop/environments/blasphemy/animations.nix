{
  hayes.blasphemy-animations.homeManager = let
    bezier = name: x1: y1: x2: y2: {
      _args = [
        name
        {
          type = "bezier";
          points = [[x1 y1] [x2 y2]];
        }
      ];
    };

    animation = leaf: speed: bezier: {
      inherit leaf speed bezier;
      enabled = true;
    };
    styled = leaf: speed: bezier: style:
      animation leaf speed bezier // {inherit style;};
  in {
    wayland.windowManager.hyprland.settings = {
      config.animations.enabled = true;

      curve = [
        (bezier "easeOutQuint" 0.23 1 0.32 1)
        (bezier "easeInOutCubic" 0.65 0.05 0.36 1)
        (bezier "linear" 0 0 1 1)
        (bezier "almostLinear" 0.5 0.5 0.75 1.0)
        (bezier "quick" 0.15 0 0.1 1)
      ];

      animation = [
        (animation "global" 10 "default")
        (animation "border" 5.39 "easeOutQuint")
        (animation "windows" 4.79 "easeOutQuint")
        (styled "windowsIn" 4.1 "easeOutQuint" "popin 87%")
        (styled "windowsOut" 1.49 "linear" "popin 87%")
        (animation "fadeIn" 1.73 "almostLinear")
        (animation "fadeOut" 1.46 "almostLinear")
        (animation "fade" 3.03 "quick")
        (animation "layers" 3.81 "easeOutQuint")
        (styled "layersIn" 4 "easeOutQuint" "fade")
        (styled "layersOut" 1.5 "linear" "fade")
        (styled "workspaces" 1.94 "almostLinear" "fade")
        (styled "workspacesIn" 1.21 "almostLinear" "fade")
        (styled "workspacesOut" 1.94 "almostLinear" "fade")
      ];
    };
  };
}
