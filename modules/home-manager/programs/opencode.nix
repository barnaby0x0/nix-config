{ config, lib, ... }:

let
  cfg = config.my.programs.opencode;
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
        provider.k8 = {
          npm = "@ai-sdk/openai-compatible";
          options.baseURL = "http://127.0.0.1:8080/v1";
          models."qwen4-35b-a3b".limit = {
            context = 65536;
            output = 8192;
          };
        };
        permission = {
          edit = "ask";
          bash = "ask";
        };
      };
    };

    xdg.configFile."opencode/agents/devops.md".text = ''
      ---
      description: Assistant Nix et Terraform
      mode: primary
      permission:
        edit: ask
        bash:
          "*": ask
          "git status*": allow
          "git diff*": allow
      ---
      Réponds en français. Fais des changements minimaux.
      Valide avec `nix flake check` ou `terraform validate`.
      Ne lance jamais de déploiement ni de `terraform apply`.
    '';
  };
}
