{hayes, ...}: {
  hayes.hyprland-desktop.includes = with hayes; [
    hyprland
    (hyprland-session {})
    xdg-portal
    gnome-keyring
    (ghostty {
      opacity = 0.8;
      windowDecoration = false;
    })
    waybar
    mako
    (fuzzel {})
    hyprlock
    (hypridle {})
    (hyprpaper {})
    wayland-utils
  ];
}
