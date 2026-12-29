{
  hayes.hyprland = {
    provides.to-hosts.nixos = {
      programs.hyprland.enable = true;
      security.polkit.enable = true;
    };

    homeManager.wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      systemd.enable = true;
      xwayland.enable = true;
    };
  };
}
