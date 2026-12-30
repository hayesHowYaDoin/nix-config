{
  hayes.fingerprint = {
    provides.to-hosts.nixos = {lib, ...}: {
      services.fprintd = {
        enable = true;
        # Otherwise every login method gets it. SDDM needs the password anyway,
        # to unlock the keyring.
        enablePam = false;
      };

      # These ask for a finger first, then fall back to the password
      security.pam.services = lib.genAttrs ["sudo" "polkit-1"] (_: {
        fprintAuth = true;
        rules.auth.fprintd.settings.timeout = 10;
      });
    };

    # hyprlock talks to the reader itself, so the password works at any time
    homeManager.programs.hyprlock.settings = {
      auth.fingerprint = {
        enabled = true;
        ready_message = "or use your fingerprint";
        present_message = "Reading fingerprint...";
      };

      label = [
        {
          text = "$FPRINTPROMPT";
          font_size = 12;
          font_family = "monospace";
          position = "0, -130";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };
}
