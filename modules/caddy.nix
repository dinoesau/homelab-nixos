# Caddy on :80, plain HTTP. Catch-all site proxying to Glance,
# which links the rest of the homelab. Reachable via LAN IP,
# tail IP and MagicDNS name (tailscale0 already trusts all ports).
{ ... }:
{
  services.caddy = {
    enable = true;
    virtualHosts.":80".extraConfig = ''
      reverse_proxy 127.0.0.1:8080
    '';
  };

  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 80 ];
}
