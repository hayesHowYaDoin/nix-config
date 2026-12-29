{
  root,
  hayes,
  ...
}: {
  hayes.blasphemy.includes = with hayes; [
    hyprland
    hyprland-mouse
    hyprland-layout
    (hyprland-keybinds {})

    xdg-portal
    gnome-keyring
    native-wayland-apps
    wayland-utils

    blasphemy-appearance
    blasphemy-animations
    blasphemy-quickshell
    (stylix {
      wallpaper = root + "/assets/wallpapers/whims_of_the_wind.webp";
    })

    (ghostty {
      opacity = 0.8;
      shader = root + "/assets/shaders/cursor.gsl";
    })
    (fuzzel {})
    hyprlock
    (hypridle {})
  ];
}
