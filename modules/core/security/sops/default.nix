{
  self,
  inputs,
  config,
  home-manager,
  hostname,
  username,
  ...
}: let
  sopsFile = self + "/secrets/secrets.yaml";
  keyFile = "/var/lib/sops-nix/key.txt";
in {
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  sops.defaultSopsFile = sopsFile;
  sops.defaultSopsFormat = "yaml";

  sops.age.keyFile = keyFile;
  sops.age.sshKeyPaths = [];

  # Sops nix fixes
  systemd.services.sops-nix = {
    unitConfig = {
      RequiresMountsFor = "/var/lib/sops-nix";
    };
  };

}
