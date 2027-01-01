{
  # Lets other machines send Nix builds here. Needs remote-deploy for SSH.
  hayes.remote-builder.nixos = {config, ...}: {
    users.groups.nix-builder = {};
    users.users.nix-builder = {
      isSystemUser = true;
      group = "nix-builder";
      useDefaultShell = true; # SSH runs the command below through it
      openssh.authorizedKeys.keys = map (key: ''restrict,command="${config.nix.package}/bin/nix-daemon --stdio" ${key}'') [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGelBj2P12HiuLwDl9ZcCvWx0T63JsdAzJm+QDRw1PTw nix-builder@shevek"
      ];
    };

    services.openssh.settings.AllowUsers = ["nix-builder"];
    nix.settings.trusted-users = ["nix-builder"]; # To accept unsigned build inputs
  };
}
