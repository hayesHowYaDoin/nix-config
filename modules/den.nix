{
  self,
  den,
  hayes,
  lib,
  ...
}: {
  den = {
    migrations.user-host-content.acknowledged = true;
    default = {
      nixos._module.args.self = self;
      nixos.nixpkgs.overlays = [self.overlays.default];
      homeManager.home.stateVersion = "25.11";
      includes = with hayes; [
        default-editor
        default-shell
        flakes
        remote-deploy
        time
        unfree
      ];
    };
    schema = {
      host.includes = [den.batteries.mutual-provider];
      user.classes = lib.mkDefault ["homeManager"];
    };
  };
}
