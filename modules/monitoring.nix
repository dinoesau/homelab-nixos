# Uptime Kuma + Beszel hub + agent. LAN-only via per-interface firewall.
{ config, lib, ... }:
{
  services.uptime-kuma = {
    enable = true;
    settings = {
      HOST = "0.0.0.0";
      PORT = "3001";
    };
  };

  services.beszel.hub = {
    enable = true;
    host = "0.0.0.0";
    port = 8090;
  };

  # Module ships `migrate history-sync` which doesn't exist in beszel 0.18.7.
  # Keep only `migrate up`, otherwise the pre-start always logs an error.
  systemd.services.beszel-hub.serviceConfig.ExecStartPre = lib.mkForce [
    "${config.services.beszel.hub.package}/bin/beszel-hub migrate up"
  ];

  services.beszel.agent = {
    enable = true;
    # Secret file must contain `KEY=<token>` (EnvironmentFile format).
    # systemd reads it as root, so 0400 root works with DynamicUser.
    environmentFile = config.sops.secrets.beszel_agent_key.path;
    environment = {
      PORT = "45876";
    };
  };

  # LAN-only: expose on wired LAN, not on tailscale0.
  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [
    3001
    8090
    45876
  ];
}
