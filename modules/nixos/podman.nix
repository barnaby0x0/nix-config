{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  cfg = config.my.podman;
in
{
  options.my.podman = {
    enable = lib.mkEnableOption "Podman rootless";

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [
        "user"
        "alice"
      ];
      description = "Utilisateurs dont le stockage Podman est persisté.";
    };

    lingerUsers = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Utilisateurs dont les services tournent sans session ouverte.";
    };

    dockerCompat = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Fournit la commande docker comme alias de podman.";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        virtualisation.containers.enable = true;
        virtualisation.podman = {
          enable = true;
          inherit (cfg) dockerCompat;
          defaultNetwork.settings.dns_enabled = true;
        };

        environment.systemPackages = [ pkgs.podman-compose ];

        users.users = lib.mkMerge [
          (lib.genAttrs cfg.users (_: {
            isNormalUser = true;
          }))
          (lib.genAttrs cfg.lingerUsers (_: {
            isNormalUser = true;
            linger = true;
          }))
        ];
      }

      # appliqué seulement si le module impermanence est importé
      (lib.optionalAttrs (options.environment ? persistence) {
        environment.persistence."/nix/persist" = {
          users = lib.genAttrs cfg.users (_: {
            directories = [ ".local/share/containers" ];
          });
        };
      })
    ]
  );
}
