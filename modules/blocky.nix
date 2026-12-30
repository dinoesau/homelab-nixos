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
      bootstrapDns = [
        "tcp+udp:1.1.1.1"
        "tcp+udp:9.9.9.9"
      ];
      blocking = {
        denylists.ads = [
          "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/pro.txt"
          "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"
        ];
        denylists.security = [
          "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/tif.medium.txt"
        ];
        allowlists.ads = [
          "/etc/blocky/allowlist.txt"
        ];
        clientGroupsBlock.default = [ "ads" "security" ];
        blockType = "zeroIp";
        loading.refreshPeriod = "24h";
      };
      customDNS.mapping = {
        "acer-laptop.lan" = "192.168.100.3";
        "homelab.lan" = "192.168.100.3";
      };
      statistics.enable = true;
      log.level = "info";
    };
  };

  environment.etc."blocky/allowlist.txt".text = ''
    p.typekit.net
  '';

  services.resolved.enable = false;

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

  networking.firewall.interfaces."enp1s0f1" = {
    allowedTCPPorts = [
      53
      4000
    ];
    allowedUDPPorts = [ 53 ];
  };
}
