{ ... }:
{
  services.uptime-kuma = {
    enable = true;
    settings = {
      HOST = "0.0.0.0";
      PORT = "3001";
    };
  };

  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 3001 ];
}
