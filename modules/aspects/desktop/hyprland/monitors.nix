{
  hayes.hyprland-monitors = {
    monitors ? [
      {
        output = "";
        mode = "preferred";
        position = "auto";
        scale = 1;
      }
    ],
    ...
  }: {
    homeManager.wayland.windowManager.hyprland.settings.monitor = monitors;
  };
}
