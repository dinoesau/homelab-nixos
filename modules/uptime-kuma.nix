# Uptime Kuma. LAN-only via per-interface firewall.
{ ... }:
{
  services.uptime-kuma = {
    enable = true;
    settings = {
      HOST = "0.0.0.0";
      PORT = "3001";
    };
  };

  # LAN-only: expose on wired LAN, not on tailscale0.
  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 3001 ];
}
