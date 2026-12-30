# Glances: system metrics with built-in web UI. Fully declarative, no secrets.
{ ... }:
{
  services.glances = {
    enable = true;
    # Glances 5 defaults to 127.0.0.1; bind all interfaces so LAN,
    # Tailscale, Glance and Uptime Kuma can reach the web UI on 61208.
    extraArgs = [
      "--webserver"
      "--bind"
      "0.0.0.0"
    ];
  };

  # LAN-only: expose on wired LAN, not on tailscale0.
  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 61208 ];
}
