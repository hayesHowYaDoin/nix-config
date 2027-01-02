{
  root,
  self,
  ...
}: {
  hayes.blasphemy-stylix.homeManager = {pkgs, ...}: {
    # Lets apps find the Stylix fonts, including as "monospace"
    fonts.fontconfig.enable = true;

    stylix = {
      image = root + "/assets/wallpapers/frog.webp";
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
        sansSerif = {
          package = pkgs.nerd-fonts.departure-mono;
          name = "DepartureMono Nerd Font Propo";
        };
      };
    };
  };
}
