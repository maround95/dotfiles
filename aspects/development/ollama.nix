{ ... }:
{
  flake.modules.nixos.ollama = { channels, ... }: {
    services.ollama = {
      enable = true;
      package = channels.unstable-small.ollama-cuda;
    };
  };
}
