{ pkgs, inputs, ... }:

{
  hardware.graphics.enable = true;

  # 48 Gio de GTT max : suppose 64 Go de RAM ou plus
  boot.kernelParams = [ "ttm.pages_limit=12582912" ];

  services.open-webui = {
    enable = true;
    host = "127.0.0.1";
    port = 3000; # le défaut (8080) entre en conflit avec llama-cpp
    openFirewall = false;
    environment = {
      OPENAI_API_BASE_URL = "http://127.0.0.1:8080/v1";
      OPENAI_API_KEY = "none";
      ENABLE_OLLAMA_API = "False";
      ANONYMIZED_TELEMETRY = "False";
      DO_NOT_TRACK = "True";
      SCARF_NO_ANALYTICS = "True";
    };
  };

  services.llama-cpp = {
    enable = true;
    # package = inputs.nixpkgs-next.legacyPackages.${pkgs.stdenv.hostPlatform.system}.llama-cpp-vulkan;
    package = inputs.nixpkgs-llm.legacyPackages.${pkgs.stdenv.hostPlatform.system}.llama-cpp-vulkan;
    openFirewall = false;

    settings = {
      host = "127.0.0.1";
      port = 8080;
      models-preset = (pkgs.formats.ini { }).generate "models-preset.ini" {
        "Qwen4-35B-A3B" = {
          hf-repo = "unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_XL";
          alias = "qwen4-35b-a3b";
          n-gpu-layers = "99";
          ctx-size = "65536";
          flash-attn = "on";
          cache-type-k = "q8_0";
          cache-type-v = "q8_0";

          # Engram sur SSD
          load-mode = "mmap";
          lazy-mode = "on";
          override-tensor = "per_layer_token_embd=CPU";

          # MTP (tête incluse dans le GGUF)
          spec-type = "draft-mtp";
          spec-draft-n-max = "2";

          # Mode thinking (défaut du modèle)
          temp = "1.0";
          top-p = "0.95";
          top-k = "20";
          min-p = "0.0";
        };

        "Qwen4-35B-A3B-uncensored" = {
          hf-repo = "unsloth/Qwen4-35B-A3B-GGUF:UD-Q4_K_XL";
          alias = "qwen4-uncensored";
          lora = "${pkgs.fetchurl {
            url = "https://huggingface.co/OS-Software/Qwen4-35B-A3B-Uncensored-Heretic-v3-GGUF/resolve/main/lora/Qwen4-35B-A3B-Uncensored-Heretic-v3-LoRA.gguf";
            # nix store prefetch-file https://huggingface.co/OS-Software/Qwen4-35B-A3B-Uncensored-Heretic-v3-GGUF/resolve/main/lora/Qwen4-35B-A3B-Uncensored-Heretic-v3-LoRA.gguf
            hash = "sha256-NaWuaGziQNZAIkMD3jbKVNE0M1jGWqOVdFU9TlGKHHw="; 
          }}";
          ctx-size = "65536";
          n-gpu-layers = "99";
          flash-attn = "on";
          cache-type-k = "q8_0";
          cache-type-v = "q8_0";
          load-mode = "mmap";
          lazy-mode = "on";
          override-tensor = "per_layer_token_embd=CPU";
        };

      };
    };
  };

  systemd.services.llama-cpp = {
    environment = {
      XDG_CACHE_HOME = "/var/cache/llama-cpp";
      MESA_SHADER_CACHE_DIR = "/var/cache/llama-cpp";
    };
    serviceConfig.CacheDirectory = "llama-cpp";
  };

  environment.persistence."/nix/persist".directories = [
    {
      directory = "/var/cache/private";
      mode = "0700";
    }
    {
      directory = "/var/lib/private";
      mode = "0700";
    }
  ];
}
