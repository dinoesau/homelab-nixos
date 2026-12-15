# Canonical sops-nix wiring for this repo.
#
# Decryption on the host uses the host's own OpenSSH ed25519 host key
# (sops-nix converts it to age internally via ssh-to-age), so no private
# age key ever has to be copied to the target. The matching age recipient
# (derived from /etc/ssh/ssh_host_ed25519_key.pub) must be listed in
# .sops.yaml alongside your personal key.
#
# Secrets are per-host: each host sets its own `sops.defaultSopsFile`
# (e.g. hosts/<host>/secrets.yml). This module only declares the shared
# sops-nix options and the secret names.
{ ... }:
{
  sops = {
    defaultSopsFormat = "yaml";

    age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

    # One YAML key per file under /run/secrets/<name>.
    # The value must be the raw secret string, nothing else.
    secrets.tailscale_auth_key = {
      # Re-run autoconnect when the key rotates.
      restartUnits = [ "tailscaled-autoconnect.service" ];
    };
  };
}
