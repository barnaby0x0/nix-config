{ pkgs, ... }:
{
  services.udisks2.enable = true;
  services.fstrim.enable = true;
  security.polkit.enable = true;

  environment.systemPackages = with pkgs; [
    python3
    util-linux
    glib
    smartmontools
    dbus
    coreutils
  ];

}
