# BlockyUI: web dashboard for Blocky DNS. LAN-only via per-interface firewall.
# Upstream ships a standalone Bun executable (no Node/Docker needed).
{ lib, pkgs, ... }:
let
  blockyUi = pkgs.stdenv.mkDerivation rec {
    pname = "blocky-ui";
    version = "2.4.0";
    src = pkgs.fetchurl {
      url = "https://github.com/GabeDuarteM/blocky-ui/releases/download/v${version}/blocky-ui-linux-x64";
      hash = "sha256-sSyhx3V7dRPNFT01YGAI8A8AMfRJ4v7uMwmqOx7V6xY=";
    };
    dontUnpack = true;
    dontStrip = true;
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    installPhase = ''
      runHook preInstall
      install -Dm755 $src $out/bin/blocky-ui
      runHook postInstall
    '';
    meta = {
      description = "Web dashboard for Blocky DNS";
      homepage = "https://github.com/GabeDuarteM/blocky-ui";
      license = lib.licenses.mit;
      platforms = [ "x86_64-linux" ];
      mainProgram = "blocky-ui";
    };
  };
in
{
  environment.etc."blocky-ui/blocky-ui.yml".text = ''
    servers:
      homelab:
        name: Homelab
        url: http://127.0.0.1:4000
  '';

  systemd.services.blocky-ui = {
    description = "BlockyUI web dashboard for Blocky DNS";
    wantedBy = [ "multi-user.target" ];
    after = [ "blocky.service" "network.target" ];
    wants = [ "blocky.service" ];
    serviceConfig = {
      ExecStart = lib.getExe blockyUi;
      DynamicUser = true;
      StateDirectory = "blocky-ui";
      WorkingDirectory = "/var/lib/blocky-ui";
      Environment = [
        "BLOCKY_UI_CONFIG=/etc/blocky-ui/blocky-ui.yml"
        "HOME=/var/lib/blocky-ui"
        "XDG_DATA_HOME=/var/lib/blocky-ui"
        "NODE_ENV=production"
        "HOSTNAME=0.0.0.0"
        "PORT=3000"
      ];
      Restart = "on-failure";
      RestartSec = 5;
      NoNewPrivileges = true;
      ProtectSystem = "strict";
      ProtectHome = true;
      PrivateTmp = true;
      ProtectKernelTunables = true;
      ProtectKernelModules = true;
      ProtectControlGroups = true;
      RestrictAddressFamilies = [ "AF_INET" "AF_INET6" "AF_UNIX" ];
      LockPersonality = true;
    };
  };

  # LAN-only: expose on wired LAN, not on tailscale0.
  networking.firewall.interfaces."enp1s0f1".allowedTCPPorts = [ 3000 ];
}
