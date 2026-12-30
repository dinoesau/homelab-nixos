{ ... }:
{
  services.glances = {
    enable = true;
    extraArgs = [
      "--webserver"
      "--bind"
      "0.0.0.0"
    ];
  };

  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 61208 ];
}
