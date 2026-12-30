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
