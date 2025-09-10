# ipxe-build
Containerized iPXE build and a simple DNS TXT service.

## iPXE build (UEFI + BIOS) on Windows

Inputs:
- `config/defaults.ipxe` is copied into the iPXE source during build.

Build (PowerShell):

```powershell
./build.ps1 -RepoUrl "https://github.com/ipxe/ipxe.git" -Ref "master"
```

Outputs:
- `out/ipxe.efi` (UEFI)
- `out/ipxe.pxe` (Legacy BIOS)

## pxedust: Flask app for DNS TXT

Run locally (Flask dev server on Linux):

```bash
./pxedust/run.sh
# Then browse: http://localhost:8000/?name=example.com
```

Response format per TXT record line:

```
Key: <key from TXT>, Value: <value from TXT record>
```

Run with Gunicorn + Nginx (Linux):

```bash
./pxedust/run_gunicorn.sh
# In another shell, start nginx with the provided config (path depends on your installation):
# sudo nginx -c /absolute/path/to/repo/pxedust/nginx.conf
# Then browse: http://localhost/?name=example.com
```


