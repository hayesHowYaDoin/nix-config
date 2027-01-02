{inputs, ...}: {
  perSystem = {
    pkgs,
    system,
    ...
  }: let
    sshConfig = pkgs.writeText "colmena-ssh-config" ''
      Host *
        IdentityFile ~/.ssh/deploy
        IdentitiesOnly yes
        # Outlasts Tailscale or the network restarting during a deploy
        ServerAliveInterval 15
        ServerAliveCountMax 8
    '';

    # Uses this machine's deploy key, see remote-deploy.nix
    colmena = pkgs.symlinkJoin {
      name = "colmena";
      paths = [inputs.colmena.packages.${system}.colmena];
      nativeBuildInputs = [pkgs.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/colmena --set-default SSH_CONFIG_FILE ${sshConfig}
      '';
      meta.mainProgram = "colmena";
    };
  in {
    packages.colmena = colmena;

    devShells.default = pkgs.mkShell {
      packages = [
        colmena
        pkgs.sops
      ];
    };
  };
}
