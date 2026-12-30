{
  modulesPath,
  lib,
  pkgs,
  ...
} @ args:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
  ];
  boot.loader.grub = {
    efiSupport = true;
    efiInstallAsRemovable = true;
    configurationLimit = 5;
  };
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
    };
  };

  environment.systemPackages = map lib.lowPrio [
    pkgs.curl
    pkgs.gitMinimal
  ];

  users.users.root.initialPassword = "1234";
  users.users.root.openssh.authorizedKeys.keys =
  [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBkyX9eAJ3fNQWar2uzRJd3cH8WCD/5bGWnBeRoKHIGx esaum@MacBook-Pro-de-Esau.local"
  ] ++ (args.extraPublicKeys or []);

  users.users."dinoesau" = {
    isNormalUser = true;
    description = "Esau";
    extraGroups = [ "networkmanager" "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBkyX9eAJ3fNQWar2uzRJd3cH8WCD/5bGWnBeRoKHIGx esaum@MacBook-Pro-de-Esau.local"
    ];
  };

  system.autoUpgrade.enable = true;
  system.autoUpgrade.dates = "weekly";

  nix.gc.automatic = true;
  nix.gc.dates = "daily";
  nix.gc.options = "--delete-older-than 10d";
  nix.settings.auto-optimise-store = true;

  nix-mineral = {
    enable = true;
    preset = [ "compatibility" ];
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
