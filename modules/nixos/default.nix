{
  apps = import ./apps;
  brightness = import ./brightness.nix;
  cachyos = import ./cachyos.nix;
  desktop = import ./desktop.nix;
  disk = import ./disk.nix;
  gaming = import ./gaming.nix;
  garbage = import ./garbage.nix;
  hardening = import ./hardening.nix;
  home-manager = import ./home-manager;
  niri = import ./niri.nix;
  performance = import ./performance.nix;
  plasma = import ./desktop/plasma.nix;
  services = import ./services;
  sops = import ./sops.nix;
  storage = import ./storage.nix;
  virt = import ./virt.nix;
  podman = import ./podman.nix;
  qwen4 = import ./qwen4.nix;
}
