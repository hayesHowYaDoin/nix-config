{hayes, ...}: {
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
    ];

    nixos = {pkgs, ...}: {
      # Named by the fuzzel and hyprlock aspects
      fonts.packages = [pkgs.nerd-fonts.jetbrains-mono];

      # Lets hyprlock check the user's password
      security.pam.services.hyprlock = {};
    };
  };
}
