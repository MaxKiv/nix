{
  pkgs,
  config,
  self,
  ...
}: let
  ollama_port = 11434;
  webUi_port = 3333;
  fqdn = "ai.demtah.top";
  sopsFile = self + "/secrets/acme-dns.env";
in {
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda; # uses nvidia gpu
    port = ollama_port;
    host = "127.0.0.1";

    # model dir
    # services.ollama.models = "\${config.services.ollama.home}/models";

    # models to install
    loadModels = [
      "qwen3.5:9b"
      "qwen3:8b"
    ];
    openFirewall = false;

    environmentVariables = {
      # Ollama's default context is small; agents like opencode need much more
      OLLAMA_CONTEXT_LENGTH = "32768";
    };
  };

  # Simple ollama web UI
  services.nextjs-ollama-llm-ui = {
    enable = true;
    port = webUi_port;
    ollamaUrl = "http://${config.services.ollama.host}:${toString ollama_port}";
  };

  # punch hole through tailscale
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [11434];

  services.nginx = {
    virtualHosts = {
      "${fqdn}" = {
        default = false;
        forceSSL = true;
        useACMEHost = fqdn;

        locations."/" = {
          proxyPass = config.services.nextjs-ollama-llm-ui.ollamaUrl;
        };
      };
    };
  };

  security.acme.certs."${fqdn}" = {
    dnsProvider = "acme-dns";
    environmentFile = config.sops.secrets.acme-dns-env.path;
  };

  # ACME secret
  sops.secrets.acme-dns-env = {
    inherit sopsFile;
    owner = "acme";
    group = "acme";
    mode = "0400";
    format = "dotenv";
  };

  # Configure ACME
  security.acme = {
    acceptTerms = true;
    defaults.email = "max@kivits.top";
  };
}
