let
  # Uses the Stylix colors in `config`, or its own when there are none
  mkPromptTheme = {
    theme,
    colors,
    sigil,
    config ? {},
  }:
    builtins.toJSON (import ./_lib/themes/${theme}.nix {
      inherit sigil;
      inherit (import ./_lib/colors/${colors}.nix {inherit config;}) colors;
    });
in {
  flake.lib = {inherit mkPromptTheme;};

  hayes.oh-my-posh.homeManager = {
    config,
    lib,
    ...
  }: {
    options.shell.oh-my-posh.themes = lib.mkOption {
      type = lib.types.attrsOf (lib.types.attrsOf lib.types.str);
      default = {};
      description = "The theme, colors and sigil for each shell's prompt.";
    };

    config.xdg.configFile = lib.mkIf (config.stylix.enable or false) (
      lib.mapAttrs' (name: settings:
        lib.nameValuePair "oh-my-posh/${name}.json" {
          text = mkPromptTheme (settings // {inherit config;});
        })
      config.shell.oh-my-posh.themes
    );
  };
}
