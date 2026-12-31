{
  # Lets Colmena deploy to a host, see hive.nix. Logins use Tailscale SSH instead,
  # whose sessions end when Tailscale restarts. That would stop a deploy halfway.
  hayes.remote-deploy.nixos = {
    services.openssh = {
      enable = true;
      ports = [2222];
      openFirewall = false; # Only reachable over Tailscale
      settings = {
        PermitRootLogin = "prohibit-password";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        AllowUsers = ["root"];
      };
    };

    # The machines that can deploy. Each has its own key, in ~/.ssh/deploy.
    users.users.root.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHy/L3qVyQl4+36wvjCZ214uMqVt7SmZtKdXQRcDbqb0 deploy@severian"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMHyzyyA3uaN4h6FZQN/Qr4HdQI0dea521v1AcSIVIHc deploy@shevek"
    ];
  };
}
