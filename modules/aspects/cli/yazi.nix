{
  hayes.yazi.homeManager = {
    lib,
    pkgs,
    ...
  }: {
    programs.yazi = {
      enable = true;
      # Makes the fzf jump (z) list directories as well as files
      package = pkgs.symlinkJoin {
        inherit (pkgs.yazi) name version meta;
        paths = [pkgs.yazi];
        nativeBuildInputs = [pkgs.makeWrapper];
        postBuild = ''
          wrapProgram $out/bin/yazi \
            --set-default FZF_DEFAULT_COMMAND "${lib.getExe pkgs.fd} --hidden --exclude .git"
        '';
      };
    };
  };
}
