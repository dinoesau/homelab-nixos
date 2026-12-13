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
      upstreams.init.strategy = "fast";
      # Top-level in 0.29 (not under upstreams): used to resolve DoH hostnames.
      bootstrapDns = [
        "tcp+udp:1.1.1.1"
        "tcp+udp:9.9.9.9"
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
        "homelab.lan" = "192.168.100.3";
      };
      log.level = "info";
    };
  };

  # Free :53 (systemd-resolved stub would conflict with blocky).
  services.resolved.enable = false;

  # Host resolves via itself, Cloudflare as boot-time fallback.
  # resolvconf left /etc/resolv.conf empty on this static networkd setup,
  # so pin a static file instead of fighting the generator.
  networking.resolvconf.enable = lib.mkForce false;
  environment.etc."resolv.conf" = lib.mkForce {
    text = ''
      nameserver 127.0.0.1
      nameserver 1.1.1.1
    '';
  };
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
