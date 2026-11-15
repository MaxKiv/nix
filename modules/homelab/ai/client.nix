{
  pkgs,
  config,
  username,
  ...
}: let
  ollama_port = 11434;
  webUi_port = 3333;
  ai_server = "100.100.1.2"; # terra
in {
  home-manager.users.${username} = {
    config,
    pkgs,
    ...
  }: {
    programs.opencode = {
      enable = true;
      settings = {
        "$schema" = "https://opencode.ai/config.json";
        model = "ollama/qwen3.5:9b";
        provider.ollama = {
          npm = "@ai-sdk/openai-compatible";
          name = "Ollama (tailnet)";
          options.baseURL = "http://${ai_server}:${toString ollama_port}/v1";
          models."qwen3.5:9b".name = "Qwen3.5 9B";
        };
      };
    };
  };
}
