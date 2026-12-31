{ config, lib, ... }:

let
  cfg = config.my.programs.opencode;

  rule = action: resource: effect: { inherit action resource effect; };
in
{
  options.my.programs.opencode.enable = lib.mkEnableOption "Opencode";

  config = lib.mkIf cfg.enable {
    programs.opencode = {
      enable = true;
      settings = {
        model = "k8/qwen4-35b-a3b";
        autoupdate = false;
        share = "disabled";

        web = {
          enable = true;
          extraArgs = [
            "--hostname"
            "127.0.0.1"
            "--port"
            "4096"
          ];
        };

        providers.k8 = {
          name = "llama.cpp sur k8";
          package = "aisdk:@ai-sdk/openai-compatible";
          settings.baseURL = "http://127.0.0.1:8080/v1";
          models."qwen4-35b-a3b" = {
            name = "Qwen4 35B";
            capabilities = {
              tools = true;
              input = [ "text" ];
              output = [ "text" ];
            };
            limit = {
              context = 65536;
              output = 8192;
            };
          };
        };

        # La dernière règle qui correspond l'emporte
        permissions = [
          (rule "edit" "*" "ask")
          (rule "shell" "*" "ask")
          (rule "shell" "git status*" "allow")
          (rule "shell" "git diff*" "allow")
          (rule "shell" "*terraform apply*" "deny")
          (rule "shell" "*terraform destroy*" "deny")
          (rule "shell" "*colmena*apply*" "deny")
          (rule "shell" "*nixos-rebuild*" "deny")
          (rule "read" "*.env" "deny")
        ];
      };
    };

    xdg.configFile."opencode/AGENTS.md".text = ''
      Réponds en français. Fais des changements minimaux.
      Valide avec `nix flake check` ou `terraform validate`.
      Ne lance jamais de déploiement.
    '';
  };
}
