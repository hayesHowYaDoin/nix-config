{
  hayes.fuzzel = {
    terminal ? "ghostty",
    ...
  }: {
    homeManager = {
      programs.fuzzel = {
        enable = true;
        settings = {
          main = {
            inherit terminal;
            layer = "overlay";
            prompt = "'> '";
            width = 40;
            lines = 12;
            horizontal-pad = 16;
            vertical-pad = 12;
            inner-pad = 8;
          };
          border = {
            width = 2;
            radius = 10;
          };
        };
      };
    };
  };
}
