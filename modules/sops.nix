{ ... }:
{
  sops = {
    defaultSopsFormat = "yaml";

    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    secrets.tailscale_auth_key = {
      restartUnits = [ "tailscaled-autoconnect.service" ];
    };
  };
}
