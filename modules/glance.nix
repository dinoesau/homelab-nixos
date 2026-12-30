# Glance dashboard: links + status monitors only. LAN-only.
{ ... }:
{
  services.glance = {
    enable = true;
    settings = {
      server = {
        host = "0.0.0.0";
        port = 8080;
      };
      pages = [
        {
          name = "Home";
          columns = [
            {
              size = "full";
              widgets = [
                {
                  type = "monitor";
                  cache = "1m";
                  title = "Services";
                  sites = [
                    {
                      title = "Glance";
                      url = "http://192.168.100.3:8080";
                    }
                    {
                      title = "Uptime Kuma";
                      url = "http://192.168.100.3:3001/dashboard";
                    }
                    {
                      title = "Glances";
                      url = "http://192.168.100.3:61208";
                    }
                    {
                      title = "BlockyUI";
                      url = "http://192.168.100.3:3000";
                    }
                  ];
                }
                {
                  type = "bookmarks";
                  groups = [
                    {
                      title = "Homelab";
                      links = [
                        {
                          title = "Glance";
                          url = "http://192.168.100.3:8080";
                        }
                        {
                          title = "Uptime Kuma";
                          url = "http://192.168.100.3:3001/dashboard";
                        }
                        {
                          title = "Glances";
                          url = "http://192.168.100.3:61208";
                        }
                        {
                          title = "BlockyUI";
                          url = "http://192.168.100.3:3000";
                        }
                      ];
                    }
                  ];
                }
              ];
            }
          ];
        }
      ];
    };
  };

  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 8080 ];
}
