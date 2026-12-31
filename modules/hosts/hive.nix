{
  self,
  inputs,
  ...
}: let
  # Hosts need the remote-deploy aspect to be deployed to
  host = name: {
    imports = self.nixosConfigurations.${name}._module.args.modules or [];
    deployment = {
      targetHost = name;
      targetUser = "root";
      targetPort = 2222;
      allowLocalDeployment = true;
    };
  };
in {
  flake.colmenaHive = inputs.colmena.lib.makeHive {
    meta = {
      nixpkgs = import inputs.nixpkgs {system = "x86_64-linux";};
      specialArgs = {inherit self inputs;};
    };

    bijaz = host "bijaz";
    blackbart = host "blackbart";
    severian = host "severian";
    shevek = host "shevek";
  };
}
