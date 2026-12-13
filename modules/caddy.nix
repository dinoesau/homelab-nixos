# Caddy: HTTP catch-all + HTTPS for `homelab` (short MagicDNS/LAN name).
# https://homelab/ uses `tls internal` because a single-label name can never
# get a public ACME cert. Clients must trust Caddy's local root CA once.
# Reachable via LAN IP, tail IP and MagicDNS name (tailscale0 trusts all ports).
{ ... }:
{
  services.caddy = {
    enable = true;
    virtualHosts.":80".extraConfig = ''
      reverse_proxy 127.0.0.1:8080
    '';
    virtualHosts."https://homelab".extraConfig = ''
      tls internal
      reverse_proxy 127.0.0.1:8080
    '';
  };

  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 80 443 ];
}
