{
  perSystem = {pkgs, ...}: {
    # Classic Windows-style cursors, in white. The arrow is about 12x19 pixels at
    # size 32. Size 64 is the same art with every pixel doubled, so it stays sharp.
    packages.retrosmart-cursors = pkgs.stdenvNoCC.mkDerivation {
      pname = "retrosmart-cursors";
      version = "4.0a";

      src = pkgs.fetchFromGitHub {
        owner = "mdomlop";
        repo = "retrosmart-x11-cursors";
        rev = "768e207ce072945a7eba9caddc71f235b2036281";
        hash = "sha256-X7F8DQt3BesAdL9nBjxEUY5O5LHAs9B2uKPzJsIfAUQ=";
      };

      nativeBuildInputs = [pkgs.imagemagick pkgs.xcursorgen];

      buildPhase = ''
        runHook preBuild
        mkdir -p png theme/cursors

        # The art uses cyan for the fill and coral for the outline
        for art in src/bitmap.base/32-*.xpm; do
          name=$(basename "$art" .xpm)
          sed 's/cyan/white/g; s/coral/black/g' "$art" > "png/$name.xpm"
          magick "png/$name.xpm" "png/$name.png"
          magick "png/$name.xpm" -scale 200% "png/$name-double.png"
        done

        # Each line is a size, the pointing spot, a picture and maybe a duration
        for cursor in src/*.in; do
          awk '$1 == 32 {
            print
            sub(/\.png$/, "-double.png", $4)
            print 64, $2 * 2, $3 * 2, $4, $5
          }' "$cursor" > frames
          xcursorgen -p png frames "theme/cursors/$(basename "$cursor" .in)"
        done

        # Other names that apps use for the same cursors
        printf 'include cursorlinks.mk\nlinks: $(addprefix theme/cursors/,$(LINKSNAMES))\n' > links.mk
        make -f links.mk links

        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/icons
        printf '[Icon Theme]\nName=Retrosmart White\n' > theme/index.theme
        cp -r theme $out/share/icons/Retrosmart-White
        runHook postInstall
      '';

      meta = {
        description = "Retro pixel art cursor theme";
        homepage = "https://github.com/mdomlop/retrosmart-x11-cursors";
        license = pkgs.lib.licenses.gpl3Only;
      };
    };
  };
}
