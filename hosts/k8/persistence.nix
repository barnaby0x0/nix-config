{ ... }:
{
  environment.persistence."/nix/persist" = {
    hideMounts = true;

    directories = [
      "/var/lib/nixos"
      "/var/lib/libvirt"
      "/var/lib/NetworkManager"
      "/etc/NetworkManager/system-connections"
      "/var/log"
      "/var/lib/sops-nix"
      "/var/lib/power-profiles-daemon"
    ];

    files = [
      "/etc/machine-id"
    ];

    users.user = {
      directories = [
        ".config"
        ".custom"
        ".dotfiles"
        ".hist"
        ".local"
        ".local/state/nix-config"
        ".password-store"
        ".secret"
        ".steam"
        "Bureau"
        "bin"
        "Documents"
        "Downloads"
        "Pictures"
        "Téléchargements"
        "Videos"
        "Workspace"
        ".wallpapers"
        ".var/app"
        {
          directory = ".gnupg";
          mode = "0700";
        }
        {
          directory = ".ssh";
          mode = "0700";
        }
        {
          directory = ".local/share/keyrings";
          mode = "0700";
        }

        {
          directory = ".zsh";
          mode = "0700";
        }
      ];
      files = [
        ".p10k.zsh"
        ".bash_history"
        ".gitconfig"
      ];
    };
  };
}
