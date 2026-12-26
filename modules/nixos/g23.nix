{ pkgs, ... }:
{
  # pilote avec un meilleur retour de force
  hardware.new-lg4ff.enable = true;

  # règles udev pour régler le volant sans root
  services.udev.packages = [ pkgs.oversteer ];
  environment.systemPackages = with pkgs; [
    oversteer
    evtest
  ];
}
