{
  # Home-manager config only reaches a user through that user's own includes
  den.aspects.shevek.provides.jordan.homeManager = {
    config,
    lib,
    pkgs,
    ...
  }: let
    # Starts every program in a package on the T1200, like `nvidia-offload`
    onNvidia = package:
      pkgs.symlinkJoin {
        inherit (package) name version meta;
        paths = [package];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          for program in $out/bin/*; do
            wrapProgram "$program" \
              --set __NV_PRIME_RENDER_OFFLOAD 1 \
              --set __NV_PRIME_RENDER_OFFLOAD_PROVIDER NVIDIA-G0 \
              --set __GLX_VENDOR_LIBRARY_NAME nvidia \
              --set __VK_LAYER_NV_optimus NVIDIA_only
          done
        '';
      };
  in {
    home.packages = with pkgs; [
      _7zz
      anki
      bitwarden-desktop
      brave
      discord
      obsidian
      pavucontrol
      spotify
      unzip

      (onNvidia blender)
      (onNvidia freecad)
    ];

    programs = {
      mpv.enable = true;
      zathura.enable = true;

      imv = {
        enable = true;
        # Stylix has no theme for it
        settings.options = with config.lib.stylix.colors; {
          background = base00;
          overlay_background_color = base01;
          overlay_text_color = base05;
          overlay_font = "${config.stylix.fonts.monospace.name}:12";
        };
      };
    };

    # These need a terminal, which other apps cannot give them
    xdg.desktopEntries = {
      yazi = {
        name = "Yazi";
        genericName = "File Manager";
        icon = "yazi";
        exec = "ghostty -e yazi %f";
        categories = ["System" "FileManager"];
        mimeType = ["inode/directory"];
      };
      nvim = {
        name = "Neovim";
        genericName = "Text Editor";
        icon = "nvim";
        exec = "ghostty -e nvim %F";
        categories = ["Utility" "TextEditor"];
        mimeType = ["text/plain"];
      };
    };

    # Replaces the ones apps wrote
    xdg.configFile."mimeapps.list".force = true;
    xdg.dataFile."applications/mimeapps.list".force = true;

    xdg.mimeApps = {
      enable = true;
      defaultApplications = let
        opensWith = app: types: lib.genAttrs types (_: app);
      in
        opensWith "brave-browser.desktop" [
          "text/html"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
        ]
        // opensWith "org.pwmt.zathura.desktop" ["application/pdf"]
        // opensWith "yazi.desktop" [
          "inode/directory"
          # Shows the archive in its folder, ready to extract
          "application/gzip"
          "application/vnd.rar"
          "application/x-7z-compressed"
          "application/x-compressed-tar"
          "application/x-tar"
          "application/x-xz-compressed-tar"
          "application/zip"
        ]
        // opensWith "imv.desktop" [
          "image/avif"
          "image/bmp"
          "image/gif"
          "image/heif"
          "image/jpeg"
          "image/png"
          "image/svg+xml"
          "image/tiff"
          "image/webp"
        ]
        // opensWith "mpv.desktop" [
          "audio/aac"
          "audio/flac"
          "audio/mp4"
          "audio/mpeg"
          "audio/ogg"
          "audio/opus"
          "audio/x-wav"
          "video/mp4"
          "video/mpeg"
          "video/quicktime"
          "video/webm"
          "video/x-matroska"
          "video/x-msvideo"
        ]
        // {
          "text/plain" = "nvim.desktop";
          "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
        };
    };
  };
}
