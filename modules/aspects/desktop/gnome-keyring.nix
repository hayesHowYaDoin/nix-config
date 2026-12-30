{
  hayes.gnome-keyring.provides.to-hosts.nixos = {
    services.gnome.gnome-keyring.enable = true;
    programs.seahorse.enable = true;

    # Hyprland doesn't tell terminals about the keyring's SSH agent
    environment.extraInit = ''
      if [ -z "$SSH_AUTH_SOCK" ] && [ -n "$XDG_RUNTIME_DIR" ]; then
        export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/gcr/ssh"
      fi
    '';
  };
}
