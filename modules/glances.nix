# Glances: system metrics with built-in web UI. Fully declarative, no secrets.
{ ... }:
{
  services.glances = {
    enable = true;
    # Default: --webserver with UI on 61208.
  };

  # LAN-only: expose on wired LAN, not on tailscale0.
  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 61208 ];
}
