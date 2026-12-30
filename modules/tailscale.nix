# Canonical Tailscale wiring: non-interactive login via a sops secret.
#
# The auth key is a (reusable or ephemeral) pre-auth key from
# https://login.tailscale.com/admin/settings/keys, stored as the
# `tailscale_auth_key` entry in hosts/laptop/secrets.yml. NixOS provides
# tailscaled-autoconnect.service, which runs `tailscale up --auth-key`
# automatically when authKeyFile is set — no custom systemd unit needed.
{ config, lib, ... }:
{
  services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets.tailscale_auth_key.path;
    openFirewall = true;
    extraUpFlags = [ "--ssh" ];
    # Exit node: "server" activa IP forwarding (sin esto anuncia pero no rutea).
    # extraSetFlags (no extraUpFlags) porque `tailscale set` corre en cada boot
    # via tailscaled-set.service; `up` solo corre al (re)autenticar.
    useRoutingFeatures = "server";
    extraSetFlags = [
      "--advertise-exit-node"
      "--advertise-routes=192.168.100.0/24"
    ];
  };

  # nix-mineral (prioridad 900) fuerza net.ipv4.ip_forward = 0, lo que
  # desactiva el reenvío aunque Tailscale ponga conf.all.forwarding = 1.
  boot.kernel.sysctl."net.ipv4.ip_forward" = lib.mkForce true;

  networking.firewall.trustedInterfaces = [
    config.services.tailscale.interfaceName
  ];
}
