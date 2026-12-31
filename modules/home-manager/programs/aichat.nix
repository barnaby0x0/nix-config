{ config, lib, ... }:
let
  cfg = config.my.programs.aichat;
in
{
  options.my.programs.aichat.enable = lib.mkEnableOption "Aichat";
  config = lib.mkIf cfg.enable {
    programs.aichat = {
      enable = true;
      settings = {
        model = "k8:qwen4-35b-a3b";
        clients = [
          {
            type = "openai-compatible";
            name = "k8";
            api_base = "http://127.0.0.1:8080/v1";
            models = [
              {
                name = "qwen4-35b-a3b";
                max_input_tokens = 65536;
                supports_function_calling = true;
              }
            ];
          }
        ];
      };
    };
  };
}
