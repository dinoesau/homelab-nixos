# Canonical sops-nix wiring for this repo.
#
# Decryption on the host uses the host's own OpenSSH ed25519 host key
# (sops-nix converts it to age internally via ssh-to-age), so no private
# age key ever has to be copied to the target. The matching age recipient
# (derived from /etc/ssh/ssh_host_ed25519_key.pub) must be listed in
# .sops.yaml alongside your personal key.
{ ... }:
{
  sops = {
    defaultSopsFile = ../sops/secrets.yml;
    defaultSopsFormat = "yaml";

    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    # One YAML key per file under /run/secrets/<name>.
    # The value must be the raw secret string, nothing else.
    secrets.tailscale_auth_key = {
      # Re-run autoconnect when the key rotates.
      restartUnits = [ "tailscaled-autoconnect.service" ];
    };
    secrets.beszel_agent_key = {
      # Value must be `KEY=<token from hub UI>` (EnvironmentFile format).
      # systemd reads it as root; restart agent on rotation.
      restartUnits = [ "beszel-agent.service" ];
    };
  };
}
