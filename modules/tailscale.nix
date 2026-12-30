{ config, lib, ... }:
{
  services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets.tailscale_auth_key.path;
    openFirewall = true;
    extraUpFlags = [ "--ssh" ];
    useRoutingFeatures = "server";
    extraSetFlags = [
      "--advertise-exit-node"
      "--advertise-routes=192.168.100.0/24"
    ];
  };

  boot.kernel.sysctl."net.ipv4.ip_forward" = lib.mkForce true;

  networking.firewall.trustedInterfaces = [
    config.services.tailscale.interfaceName
  ];
}
