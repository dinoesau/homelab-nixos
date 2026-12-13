
## Installing NixOS on the homelab host over SSH

```bash
nix run nixpkgs#nixos-anywhere -- \
  --flake .#laptop \
  --generate-hardware-config nixos-facter facter.json \
  root@192.168.100.3
```


### Update password after install for `root` and `dinoesau` user

Update root password

```bash
sudo passwd -l root
```

Update dinoesau password

```bash
sudo passwd -l dinoesau
```

## Updating OS Host over ssh

```bash
nix run nixpkgs#nixos-rebuild -- \
  --flake .#laptop \
  --target-host root@192.168.100.3 \
  --build-host root@192.168.100.3 \
  --no-reexec switch
```

### Clean Reinstall (nix-mineral bypass)

The blocker is only that nixos-anywhere hardcodes /root/kexec, and your current system mounts /root as noexec (via nix-mineral). 

Temporary remount (simplest, hardening returns after reinstall anyway since disko wipes):

```bash
ssh root@192.168.100.3 'mount -o remount,exec /root'
```

Now you can run the install command as always

## SOPS + Tailscale (laptop host)

Configuracion ya cableada en el repo:

- `flake.nix` → input `sops-nix` (follows `nixpkgs`), modulo `sops-nix.nixosModules.sops` en `nixosConfigurations.laptop`.
- `modules/sops.nix` → `sops.defaultSopsFile = ../sops/secrets.yml`, descifra con la host key del propio servidor (`age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ]`). No hay llave age privada en el target.
- `modules/tailscale.nix` → `services.tailscale` con `authKeyFile = config.sops.secrets.tailscale_auth_key.path`, `openFirewall = true`, `--ssh`.
- `.sops.yaml` → recipients: tu llave personal (`&primary`) + el host (`&laptop`).
- `sops/secrets.yml` → el secreto vive bajo la llave `tailscale_auth_key` y aparece en el host como `/run/secrets/tailscale_auth_key` (solo root). `tailscaled-autoconnect.service` hace `tailscale up --auth-key` solo; el estado persiste en `/var/lib/tailscale`.

Ningun comando aqui requiere `nix` en tu Mac salvo `nixos-rebuild`/`nixos-anywhere` (que por definicion lo necesitan).

### 0. Base en tu Mac (una vez)

Nix ya esta instalado (2.35.4 multi-user) con flakes activos en `~/.config/nix/nix.conf`; solo le faltaba el hook de shell y ya quedo agregado a tu `~/.zshrc`. Abre una terminal nueva (o `source ~/.zshrc`) y verifica:

```bash
nix --version   # debe imprimir la version, no "command not found"
```

Herramientas:

```bash
brew install sops age
export SOPS_AGE_KEY='AGE-SECRET-KEY-PQ-1...solo-tu-la-tienes...'
sops filestatus sops/secrets.yml   # {"encrypted":true} = todo bien
```

### 1. Renombrar `AUTH_KEY` → `tailscale_auth_key`

La config espera `tailscale_auth_key`. Solo tu puedes descifrar, asi que el rename lo haces tu:

```bash
sops sops/secrets.yml
# en el editor: cambia la linea `AUTH_KEY:` por `tailscale_auth_key:`, guarda y cierra
sops filestatus sops/secrets.yml   # debe decir {"encrypted":true}
grep -E '^[A-Za-z_]+:' sops/secrets.yml  # debe listar tailscale_auth_key, no AUTH_KEY
```

El valor debe ser una pre-auth key reusable de https://login.tailscale.com/admin/settings/keys (reusable, expira max. 90 dias; con reusable una reinstall futura no te deja fuera). Para pegarla: `sops sops/secrets.yml` y reemplaza el valor.

### 2. Darle acceso al host (una vez por host; repetir si reinstalas, ver nota)

El host descifra con su propia host key SSH. Conviertela a recipient age con `ssh-to-age` (via `nix run`, sin instalar nada):

```bash
ssh root@192.168.100.3 'cat /etc/ssh/ssh_host_ed25519_key.pub' | nix run nixpkgs#ssh-to-age --
# ejemplo de salida: age1xyz... (NO es la llave privada, es publica, se puede commitear)
```

Copia esa salida y verifica que sea la misma que ya esta registrada en `.sops.yaml` (linea `&laptop` — ya la puse por ti). Luego re-cifra para ese recipient:

```bash
sops updatekeys sops/secrets.yml
git add .sops.yaml sops/secrets.yml
git commit -m "sops: grant laptop host access"
```

### 3. Aplicar en el host

```bash
nix run nixpkgs#nixos-rebuild -- \
  --flake .#laptop \
  --target-host root@192.168.100.3 \
  --build-host root@192.168.100.3 \
  --no-reexec switch
```

### 4. Verificar en el host

```bash
ssh root@192.168.100.3 'systemctl status tailscaled-autoconnect --no-pager; tailscale status; ls -l /run/secrets/tailscale_auth_key'
```

Esperado: `tailscaled-autoconnect` activo, `tailscale status` muestra el nodo logueado, y `/run/secrets/tailscale_auth_key` existe con `0400 root:root`.

### Nota reinstall: la host key cambia

Disko borra el disco, asi que un reinstall genera host keys nuevas y el cifrado anterior ya no le sirve al host. Tu llave personal sigue siendo recipiente valido, asi que basta repetir el paso 2 (`ssh-to-age` + `updatekeys`) y rebuild. Nada secreto que copiar a mano.

### Rotar la auth key

Genera una nueva en la admin console, `sops sops/secrets.yml` para actualizar el valor, commit + rebuild. `restartUnits` ya reinicia `tailscaled-autoconnect` al cambiar el secreto.
