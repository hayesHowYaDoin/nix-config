{
  # Deletes generations older than `days`, but always keeps the newest
  # `minGenerations` of each profile, then cleans the Nix store
  hayes.nix-gc = {
    minGenerations ? 10,
    days ? 30,
    dates ? "weekly",
    ...
  }: {
    nixos = {
      config,
      lib,
      pkgs,
      ...
    }: let
      users = lib.filter (user: user.isNormalUser) (lib.attrValues config.users.users);

      # Nix can delete by age or by count, but can't combine the two
      trim = pkgs.writeShellScript "trim-generations" ''
        set -euo pipefail
        export PATH=${lib.makeBinPath [config.nix.package pkgs.coreutils]}
        profile=$1
        cutoff=$(date --date "${toString days} days ago" "+%Y-%m-%d %H:%M:%S")

        nix-env --profile "$profile" --list-generations \
          | head --lines=-${toString minGenerations} \
          | while read -r id day time current; do
            if [[ -z $current && "$day $time" < $cutoff ]]; then
              nix-env --profile "$profile" --delete-generations "$id"
            fi
          done
      '';
    in {
      nix.gc = {
        automatic = true;
        inherit dates;
      };

      systemd.services.nix-gc.preStart =
        ''
          ${trim} /nix/var/nix/profiles/system
        ''
        + lib.concatMapStrings (user: ''
          profile=${user.home}/.local/state/nix/profiles/profile
          if [ -e "$profile" ]; then
            HOME=${user.home} ${lib.getExe' pkgs.util-linux "runuser"} -u ${user.name} -- ${trim} "$profile"
          fi
        '')
        users;

      # Limits the boot menu, which keeps /boot from filling up
      boot.loader = {
        systemd-boot.configurationLimit = lib.mkDefault minGenerations; # Lanzaboote too
        generic-extlinux-compatible.configurationLimit = lib.mkDefault minGenerations; # Raspberry Pi
      };
    };
  };
}
