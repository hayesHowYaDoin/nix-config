{inputs, ...}: {
  hayes.stylix = {
    scheme ? "catppuccin-mocha",
    wallpaper ? null,
    ...
  }: {
    homeManager = {pkgs, ...}: {
      imports = [inputs.stylix.homeModules.stylix];

      # Lets apps find the Stylix fonts, including as "monospace"
      fonts.fontconfig.enable = true;

      stylix = {
        enable = true;
        base16Scheme = "${pkgs.base16-schemes}/share/themes/${scheme}.yaml";
        image = wallpaper;
        # Keep hyprlock's blurred screenshot instead of the wallpaper
        targets.hyprlock.image.enable = false;
        fonts.monospace = {
          package = pkgs.nerd-fonts.jetbrains-mono;
          name = "JetBrainsMono Nerd Font";
        };
      };
    };
  };
}
