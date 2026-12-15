
## Installing NixOS on the homelab host over SSH

```bash
nix run nixpkgs#nixos-anywhere -- \
  --flake .#laptop \
  --generate-hardware-config nixos-facter ./hosts/laptop/facter.json \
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

## Adding a second host

Cada host tiene su carpeta con su `facter.json` (no se comparten):

```bash
mkdir hosts/servidor2
# copiar hosts/laptop/default.nix, disk-config.nix y facter.json como base;
# ajustar hostname/red en default.nix y el device by-id en disk-config.nix
nix run nixpkgs#nixos-anywhere -- \
  --flake .#servidor2 \
  --generate-hardware-config nixos-facter ./hosts/servidor2/facter.json \
  root@<IP>
git add hosts/servidor2/facter.json
```

Y en `flake.nix` agregar un bloque `nixosConfigurations.servidor2` igual al de `laptop` pero apuntando a `./hosts/servidor2/default.nix` y `hardware.facter.reportPath = ./hosts/servidor2/facter.json;`.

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

### 1. Darle acceso al host 

Una vez por host; repetir si reinstalas, ver nota. 

El host descifra con su propia host key SSH. Conviertela a recipient age con `ssh-to-age`.

```bash
ssh root@192.168.100.3 'cat /etc/ssh/ssh_host_ed25519_key.pub' | nix run nixpkgs#ssh-to-age --
```

Copia esa salida y verifica que sea la misma que ya esta registrada en `.sops.yaml`.

```bash
sops updatekeys hosts/laptop/secrets.yml
git add .sops.yaml hosts/laptop/secrets.yml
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

### Nota reinstall: la host key cambia

Disko borra el disco, asi que un reinstall genera host keys nuevas y el cifrado anterior ya no le sirve al host. Tu llave personal sigue siendo recipiente valido, asi que basta repetir el paso 2 (`ssh-to-age` + `updatekeys`) y rebuild. Nada secreto que copiar a mano.

## Backups fuera del repo

El repo guarda configuracion, no datos ni llaves. Respaldar aparte:

- Llave age personal (`keys.txt`, excluida por `.gitignore`): sin ella no puedes editar ni rotar `hosts/laptop/secrets.yml`.
- Host keys SSH del host (`/etc/ssh/ssh_host_*`): sops-nix descifra con la host key. Si se pierden, hay que repetir el paso 2 de SOPS (`ssh-to-age` + `updatekeys`).
- Datos de los servicios en el disco del host (`/var/lib`, media, etc.): disko formatea en cada reinstall, el repo no los cubre.
