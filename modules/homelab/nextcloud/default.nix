# Nextcloud: The selfhosted GSuite (drive, calendar, whatever)
{
  config,
  pkgs,
  ...
}: let
  fqdn = "cloud.demtah.top";
  homeDir = "/data/nextcloud";
in {
  sops.secrets = {
    "nextcloud/admin" = {
      neededForUsers = true;
    };
  };

  # Note the nextcloud nixos module configures nginx vhost itself
  services.nextcloud = {
    enable = true;
    hostName = fqdn;
    https = true;
    home = homeDir;

    database.createLocally = true;

    config = {
      dbtype = "pgsql";
      # adminpassFile = config.sops.secrets."nextcloud/admin".path;
    };

    configureRedis = true;

    settings = {
      default_phone_region = "NL";
    };

    package = pkgs.nextcloud35;
    extraAppsEnable = true;
    extraApps = {
      inherit (config.services.nextcloud.package.packages.apps) contacts calendar tasks; #onlyoffice;
    };
  };

  services.nginx.virtualHosts.${config.services.nextcloud.hostName} = {
    forceSSL = true;
    default = false;
    # enableACME = true;
    useACMEHost = fqdn;
  };

  security.acme.certs."${fqdn}" = {
    dnsProvider = "acme-dns";
    environmentFile = config.sops.secrets.acme-dns-env.path;
  };
}
