# Declarative DNS + adblock. LAN serves on :53, host itself uses 127.0.0.1.
{ lib, ... }:
{
  services.blocky = {
    enable = true;
    settings = {
      ports = {
        dns = 53;
        http = 4000;
      };
      upstreams.groups.default = [
        "https://one.one.one.one/dns-query"
        "https://dns.quad9.net/dns-query"
      ];
      blocking = {
        denylists.ads = [
          "https://s3.amazonaws.com/lists.disconnect.me/simple_ad.txt"
          "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"
        ];
        clientGroupsBlock.default = [ "ads" ];
      };
      customDNS.mapping = {
        "acer-laptop.lan" = "192.168.100.3";
      };
      log.level = "info";
    };
  };

  # Free :53 (systemd-resolved stub would conflict with blocky).
  services.resolved.enable = false;

  # Host resolves via itself, Cloudflare as boot-time fallback.
  networking.nameservers = lib.mkForce [
    "127.0.0.1"
    "1.1.1.1"
  ];
  systemd.network.networks."10-enp1s0f1".dns = lib.mkForce [
    "127.0.0.1"
    "1.1.1.1"
  ];

  # LAN-only: only enp1s0f1 gets :53/:4000. Tailscale iface stays closed.
  networking.firewall.interfaces."enp1s0f1" = {
    allowedTCPPorts = [
      53
      4000
    ];
    allowedUDPPorts = [ 53 ];
  };
}
