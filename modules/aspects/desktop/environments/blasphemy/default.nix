{
  root,
  hayes,
  ...
}: {
  hayes.blasphemy.includes = with hayes; [
    hyprland
    hyprland-mouse
    hyprland-layout
    (hyprland-keybinds {
      launcher = "quickshell --config blasphemy ipc call island toggleLauncher";
      logout = "quickshell --config blasphemy ipc call island togglePower";
    })

    xdg-portal
    gnome-keyring
    native-wayland-apps
    wayland-utils

    blasphemy-appearance
    blasphemy-animations
    blasphemy-quickshell
    (stylix {
      wallpaper = root + "/assets/wallpapers/frog.webp";
    })

    (ghostty {
      opacity = 0.8;
      shader = root + "/assets/shaders/cursor.gsl";
    })
    hyprlock
    (hypridle {})
  ];
}
