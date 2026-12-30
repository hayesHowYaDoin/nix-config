{
  inputs,
  self,
  ...
}: {
  hayes.stylix = {
    scheme ? "catppuccin-mocha",
    wallpaper ? null,
    polarity ? "dark",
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
        inherit polarity;
        # Keep hyprlock's blurred screenshot instead of the wallpaper
        targets.hyprlock.image.enable = false;
        cursor = {
          package = self.packages.${pkgs.stdenv.hostPlatform.system}.retrosmart-cursors;
          name = "Retrosmart-White";
          size = 64;
        };
        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.departure-mono;
            name = "DepartureMono Nerd Font";
          };
          # The same font, with icons that take up their natural width
          sansSerif = {
            package = pkgs.nerd-fonts.departure-mono;
            name = "DepartureMono Nerd Font Propo";
          };
        };
      };
    };
  };
}
