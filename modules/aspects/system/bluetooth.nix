{
  hayes.bluetooth.nixos = {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          # Enable A2DP sink for audio
          Enable = "Source,Sink,Media,Socket";
          # Make controller pairing easier
          FastConnectable = true;
          # Remember paired devices
          JustWorksRepairing = "always";
        };
      };
    };

    # Bluetooth manager GUI (optional, for initial pairing)
    # Can also pair via bluetoothctl
    services.blueman.enable = true;
  };
}
