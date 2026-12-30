# laptop: portable machine with GUI. Includes media services.
# Regenerate hardware report on target with:
#   sudo nixos-facter -o hosts/laptop/facter.json
{ ... }:

{
  imports = [ ./disk-config.nix ../../modules/media.nix ../../modules/sops.nix ../../modules/tailscale.nix ../../modules/blocky.nix ../../modules/blocky-ui.nix ../../modules/uptime-kuma.nix ../../modules/glances.nix ../../modules/glance.nix ../../modules/caddy.nix ];

  networking.hostName = "homelab";

  # Host-local secrets. Only used on this host.
  sops.defaultSopsFile = ./secrets.yml;

  # Wired is static, no DHCP. Same 192.168.100.3/24 as the old lease, so hitless.
  networking.useDHCP = false;
  networking.dhcpcd.extraConfig = "nohook hostname";

  systemd.network.enable = true;
  systemd.network.networks."10-enp1s0f1" = {
    matchConfig.Name = "enp1s0f1";
    address = [ "192.168.100.3/24" ];
    routes = [ { Gateway = "192.168.100.1"; } ];
    dns = [ "192.168.100.1" "8.8.8.8" "1.1.1.1" ];
    networkConfig = {
      DHCP = "no";
      IPv6AcceptRA = true;
      IPv6PrivacyExtensions = "kernel";
    };
    dhcpV4Config.UseHostname = false;
    dhcpV6Config.UseHostname = false;
  };

  # Wireless stays DHCP as fallback, but never adopts transient hostname.
  # Optional link: never block boot/switch waiting for wifi carrier.
  systemd.network.networks."10-wlp2s0" = {
    matchConfig.Name = "wlp2s0";
    linkConfig.RequiredForOnline = "no";
    networkConfig.DHCP = "yes";
    dhcpV4Config.UseHostname = false;
    dhcpV4Config.RouteMetric = 2048;
    dhcpV6Config.UseHostname = false;
  };

  services.xserver.xkb = {
    layout = "latam";
    variant = "";
  };

  time.timeZone = "America/Mexico_City";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "la-latin1";

  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
    HandleLidSwitchExternalPower = "ignore";
  };

  services.upower.ignoreLid = true;

  # Fijado al instalar. No subir a ciegas: stateVersion solo se cambia al
  # reinstalar/migrar, nunca en un update rutinario.
  system.stateVersion = "24.05";

  system.autoUpgrade = {
    enable = true;
    flake = "github:dinoesau/homelab-nixos#laptop";
    flags = [ "--print-build-logs" ];
    dates = "weekly";
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
