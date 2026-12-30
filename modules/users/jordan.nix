{
  den,
  hayes,
  inputs,
  ...
}: {
  den.aspects.jordan = {
    includes = [
      den.batteries.define-user
      den.batteries.primary-user
      hayes.git
      hayes.yazi
    ];

    provides.to-hosts.nixos = {pkgs, ...}: {
      users.users.jordan = {
        description = "jordan";
        extraGroups = ["dialout"];
        shell = pkgs.zsh;
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICx+FQoYu6ykzRxgh8h4etpw33a+D5vWXKOgHruaDUBA jordan@nixos"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHG9VXoDrySZsHv+euMP+AG9NtR2zpOKWyXBUWlvhzfE jordanhayes98@gmail.com" # Shevek
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDa7wiJaf4rCpN+MOTI0dBHYZiMWqXWd6v4m9WzhHsZP jordanhayes98@gmail.com" # Bijaz
        ];
      };
      programs.zsh.enable = true;
    };

    homeManager = {pkgs, ...}: {
      shell.git = {
        name = "hayesHowYaDoin";
        email = "jordanhayes98@gmail.com";
      };

      home.packages = with pkgs; [
        bat
        caligula
        chafa
        coreutils
        devenv
        direnv
        dust
        eza
        fastmod
        fd
        fzf
        htop
        lazygit
        nitch
        oh-my-posh
        presenterm
        ripgrep
        tldr
        tmux
        typst
        usbutils
        xclip
        zip
        zoxide

        inputs.claude-code-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
  };
}
