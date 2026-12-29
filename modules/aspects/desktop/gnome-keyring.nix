{
  hayes.gnome-keyring.provides.to-hosts.nixos = {
    services.gnome.gnome-keyring.enable = true;
    programs.seahorse.enable = true;
  };
}
