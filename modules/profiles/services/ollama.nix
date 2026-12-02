{ pkgs, ... }: {
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    host = "0.0.0.0";
    port = 11434;
    openFirewall = true;

    # The GPU is shared with Frigate and Subgen, so stick to a model that fits
    # in the remaining VRAM
    loadModels = [
      "qwen3:8b"
      "nomic-embed-text"
    ];
  };
}
