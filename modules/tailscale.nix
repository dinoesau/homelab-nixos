# Canonical Tailscale wiring: non-interactive login via a sops secret.
#
# The auth key is a (reusable or ephemeral) pre-auth key from
# https://login.tailscale.com/admin/settings/keys, stored as the
# `tailscale_auth_key` entry in sops/secrets.yml. NixOS provides
# tailscaled-autoconnect.service, which runs `tailscale up --auth-key`
# automatically when authKeyFile is set — no custom systemd unit needed.
{ config, ... }:
{
  services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets.tailscale_auth_key.path;
    openFirewall = true;
    extraUpFlags = [ "--ssh" ];
  };

  networking.firewall.trustedInterfaces = [
    config.services.tailscale.interfaceName
  ];
}
