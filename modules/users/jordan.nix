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
      hayes.zsh
    ];

    provides.to-hosts.nixos = {pkgs, ...}: {
      users.users.jordan = {
        description = "jordan";
        extraGroups = ["dialout"];
        shell = pkgs.zsh;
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
