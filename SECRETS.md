# Secrets - guia diaria (SOPS + age)

## Instalacion

Mac:
```bash
brew install sops age
```

Linux (Debian/Ubuntu):
```bash
sudo apt update && sudo apt install -y age
sudo dpkg -i sops_*.amd64.deb
```
Baja el `.deb` de `https://github.com/getsops/sops/releases`.
`sops` no esta en `apt`.

Windows (PowerShell):
```powershell
winget install --id FiloSottile.age
winget install --id SecretsOPerationS.SOPS
```

Verifica con `sops --version` y `age --version`.

## Setup: agregar `SOPS_AGE_KEY`

```bash
export SOPS_AGE_KEY='AGE-SECRET-KEY-...pedida-al-owner...'
sops -d hosts/laptop/secrets.yml
```

Guarda la llave en `~/.zshrc` o `~/.bashrc` para no exportarla cada vez.
Nunca hagas commit de `keys.txt` ni de la llave.

## Editar

```bash
sops hosts/laptop/secrets.yml
```

Guarda y cierra, haz commit solo si ves `ENC[AES256_GCM,...]`.

## Verificar

```bash
sops filestatus hosts/laptop/secrets.yml
```

`{"encrypted":true}` = listo para commit.
`{"encrypted":false}` = no subir, cifrar primero.

## GitLab CI

`SOPS_AGE_KEY` ya esta en variables CI/CD (masked, protected).
Nunca escribas archivos descifrados a disco.
Manten todo en memoria o pipe.

```yaml
script:
  - sops filestatus hosts/laptop/secrets.yml
  - sops exec-env hosts/laptop/secrets.yml 'npm run build'
  - sops decrypt hosts/laptop/secrets.yml | kubectl apply -f -
```

`exec-env` solo funciona con archivo plano `string:string`.
Si tienes arrays o bools, usa `decrypt` con pipe o `--extract`.
No subas descifrados a `artifacts`, `cache`, ni logs.
