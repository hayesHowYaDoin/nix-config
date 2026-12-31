{
  # Called as a functor so each name is its own aspect. As a plain function, den
  # would only keep the first one a host includes.
  hayes.tailscale-serve.__functor = _: {
    name,
    port,
    upstream ? "http://localhost:${toString port}",
    ...
  }: {
    name = "tailscale-serve/${name}";
    nixos = {pkgs, ...}: {
      systemd.services."tailscale-serve-${name}" = {
        description = "Tailscale Serve for ${name}";
        after = ["tailscaled.service"];
        wants = ["tailscaled.service"];
        wantedBy = ["multi-user.target"];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          until ${pkgs.tailscale}/bin/tailscale status >/dev/null 2>&1; do
            sleep 2
          done
          # Tailscale rejects changes made at the same time
          ${pkgs.util-linux}/bin/flock /run/tailscale-serve.lock \
            ${pkgs.tailscale}/bin/tailscale serve --bg --https ${toString port} ${upstream}
        '';
        preStop = ''
          ${pkgs.util-linux}/bin/flock /run/tailscale-serve.lock \
            ${pkgs.tailscale}/bin/tailscale serve --https ${toString port} off || true
        '';
      };
    };
  };
}
