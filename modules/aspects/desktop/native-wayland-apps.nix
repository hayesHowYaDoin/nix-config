{
  # Makes Firefox, Chromium and Electron apps skip XWayland
  hayes.native-wayland-apps.provides.to-hosts.nixos = {
    environment.sessionVariables = {
      MOZ_ENABLE_WAYLAND = "1";
      NIXOS_OZONE_WL = "1";
    };
  };
}
