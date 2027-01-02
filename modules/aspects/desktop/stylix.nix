{inputs, ...}: {
  hayes.stylix = {
    scheme ? "catppuccin-mocha",
    polarity ? "dark",
    ...
  }: {
    homeManager = {
      osConfig,
      pkgs,
      ...
    }: {
      imports = [inputs.stylix.homeModules.stylix];

      # Stylix adds GNOME settings, which can only be saved where dconf is on
      dconf.enable = osConfig.programs.dconf.enable;

      stylix = {
        enable = true;
        base16Scheme = "${pkgs.base16-schemes}/share/themes/${scheme}.yaml";
        inherit polarity;
      };
    };
  };
}
