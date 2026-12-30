{ ... }:
{
  environment.persistence."/nix/persist" = {
    hideMounts = true;

    directories = [
      "/etc/NetworkManager/system-connections"
      "/var/lib/NetworkManager"
      "/var/lib/libvirt"
      "/var/lib/nixos"
      "/var/lib/power-profiles-daemon"
      "/var/lib/sops-nix"
      "/var/lib/systemd/backlight"
      "/var/log"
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
        ".local/state/wireplumber"
        ".password-store"
        ".secret"
        ".steam"
        ".var/app"
        ".wallpapers"
        "Bureau"
        "Documents"
        "Downloads"
        "Pictures"
        "Téléchargements"
        "Videos"
        "Workspace"
        "bin"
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
