{
  # Sends Nix builds to a host with the remote-builder aspect
  hayes.remote-builds = {
    hostName,
    hostKey, # Public, from /etc/ssh/ssh_host_ed25519_key.pub on the builder
    systems,
    maxJobs,
    sshKey ? "/home/jordan/.ssh/nix-builder",
    ...
  }: {
    nixos = {
      nix = {
        distributedBuilds = true;
        buildMachines = [
          {
            hostName = "${hostName}-builder";
            protocol = "ssh-ng";
            inherit systems maxJobs;
            supportedFeatures = ["benchmark" "big-parallel" "kvm" "nixos-test"];
          }
        ];
        # The builder downloads what it can instead of receiving it from here
        settings.builders-use-substitutes = true;
      };

      programs.ssh = {
        # buildMachines can't set a port
        extraConfig = ''
          Host ${hostName}-builder
            HostName ${hostName}
            Port 2222
            User nix-builder
            IdentityFile ${sshKey}
            IdentitiesOnly yes
            ConnectTimeout 5
        '';
        knownHosts."[${hostName}]:2222".publicKey = hostKey;
      };
    };
  };
}
