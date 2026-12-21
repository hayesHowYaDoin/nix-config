{
  # Moonlight - open source NVIDIA GameStream client
  # For streaming games from a PC with an NVIDIA GPU
  hayes.moonlight.nixos = {pkgs, ...}: {
    environment.systemPackages = [pkgs.moonlight-qt];

    # Moonlight uses ports 47984-47990 for streaming
    networking.firewall = {
      allowedTCPPorts = [47984 47989 47990];
      allowedUDPPorts = [47998 47999 48000 48010];
    };
  };
}
