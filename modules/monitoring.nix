# Uptime Kuma + Beszel hub + agent. LAN-only via per-interface firewall.
{ ... }:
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

  services.beszel.agent = {
    enable = true;
    # Agent listens on 45876. Hub connects to the agent, so no HUB_URL needed.
    # First boot runs without KEY; open hub UI -> Add System -> copy KEY,
    # then put it in sops as beszel_agent_key and wire environmentFile.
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
