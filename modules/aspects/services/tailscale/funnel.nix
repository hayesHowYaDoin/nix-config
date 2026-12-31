{
  # Called as a functor so each name is its own aspect. As a plain function, den
  # would only keep the first one a host includes.
  hayes.tailscale-funnel.__functor = _: {
    name,
    port,
    httpsPort ? null,
    ...
  }: {
    name = "tailscale-funnel/${name}";
    nixos = {pkgs, ...}: {
      systemd.services."tailscale-funnel-${name}" = {
        description = "Tailscale Funnel for ${name}";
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
            ${pkgs.tailscale}/bin/tailscale funnel --bg ${
            if httpsPort != null
            then "--https=${toString httpsPort} "
            else ""
          }${toString port}
        '';
        preStop = ''
          ${pkgs.util-linux}/bin/flock /run/tailscale-serve.lock \
            ${pkgs.tailscale}/bin/tailscale funnel --https=${toString (
            if httpsPort != null
            then httpsPort
            else 443
          )} off || true
        '';
      };
    };
  };
}
