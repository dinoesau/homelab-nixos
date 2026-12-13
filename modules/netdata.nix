# Netdata: system metrics with web UI. Fully declarative, no secrets.
{ ... }:
{
  services.netdata = {
    enable = true;
    enableAnalyticsReporting = false;
  };

  # LAN-only: expose on wired LAN, not on tailscale0.
  # Default dashboard port 19999.
  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 19999 ];
}
