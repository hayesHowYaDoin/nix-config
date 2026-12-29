{
  root,
  hayes,
  ...
}: {
  den.aspects.shevek = {
    includes = with hayes; [
      audio
      (sddm {})
    ];

    # Home-manager config only reaches a user through that user's own includes
    provides.jordan.includes = with hayes; [
      hyprland
      (hyprland-session {})
      (ghostty {})
      (fuzzel {})
      hyprlock
      (hypridle {})
      wayland-utils
      (stylix {wallpaper = root + "/assets/wallpapers/whims_of_the_wind.webp";})
      quickshell
    ];

    nixos = {
      # Lets hyprlock check the user's password
      security.pam.services.hyprlock = {};

      # Reports battery state to the bar
      services.upower.enable = true;
    };
  };
}
