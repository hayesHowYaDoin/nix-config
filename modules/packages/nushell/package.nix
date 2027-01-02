{self, ...}: {
  perSystem = {
    config,
    pkgs,
    system,
    ...
  }: let
    inherit (self.lib) wrapShell;
    themeFile = config.shell.oh-my-posh.themeFiles.nushell;

    # Made here and not when nu starts, because oh-my-posh runs nu to install its
    # script. That nu would be this one, which would run oh-my-posh again, forever.
    initScripts = pkgs.runCommand "nushell-init-scripts" {} ''
      export HOME=$TMPDIR
      mkdir -p $out
      ${pkgs.zoxide}/bin/zoxide init --cmd cd nushell > $out/zoxide.nu
      ${pkgs.oh-my-posh}/bin/oh-my-posh init nu --config ${themeFile} --print > $out/oh-my-posh.nu
    '';

    configFile = pkgs.writeText "config.nu" ''
      $env.config = {
        show_banner: false
        completions: {
          case_sensitive: false
          quick: true
          partial: true
          algorithm: "fuzzy"
        }
        history: {
          max_size: 5000
          sync_on_enter: true
          file_format: "sqlite"
        }
        edit_mode: vi
        shell_integration: {
          osc2: true
          osc7: true
          osc8: true
          osc9_9: false
          osc133: true
          osc633: true
          reset_application_mode: true
        }
        hooks: {
          env_change: {
            PWD: [
              { ||
                if (which direnv | is-empty) {
                  return
                }
                direnv export json | from json | default {} | load-env
              }
            ]
          }
        }
      }

      source ${initScripts}/zoxide.nu
      source ${initScripts}/oh-my-posh.nu
      $env.POSH_SESSION_ID = (random uuid) # The script has the one from its build
    '';

    envFile = pkgs.writeText "env.nu" ''
      $env.ENV_CONVERSIONS = {
        "PATH": {
          from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
          to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
        }
        "Path": {
          from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
          to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
        }
      }

      $env.NU_LIB_DIRS = [
        ($nu.default-config-dir | path join 'scripts')
      ]

      $env.NU_PLUGIN_DIRS = [
        ($nu.default-config-dir | path join 'plugins')
      ]
    '';

    configDir = pkgs.runCommand "nushell-config" {} ''
      mkdir -p $out
      ln -s ${configFile} $out/config.nu
      ln -s ${envFile} $out/env.nu
    '';
  in {
    shell.oh-my-posh.themes.nushell = {
      theme = "pristine";
      colors = "cool";
      sigil = "✪";
    };

    packages.nushell = wrapShell {
      inherit pkgs;
      package = pkgs.nushell;
      runtimeDependencies = with pkgs; [
        fzf
        zoxide
        direnv
        oh-my-posh
        eza
        bat
        dust
        lazygit
        self.packages.${system}.neovim
      ];
      flags = [
        {
          name = "--config";
          value = "${configDir}/config.nu";
        }
        {
          name = "--env-config";
          value = "${configDir}/env.nu";
        }
      ];
    };
  };
}
