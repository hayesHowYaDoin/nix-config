{
  hayes.cliphist.homeManager = {
    services.cliphist = {
      enable = true;
      extraOptions = [
        # Kept in memory, in a folder that is deleted on logout (%t)
        "-db-path"
        "%t/cliphist.db"
        "-max-items"
        "100"
      ];
    };
  };
}
