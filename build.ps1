Param(
	[string]$RepoUrl = "https://github.com/ipxe/ipxe.git",
	[string]$Ref = "master",
	[string]$BootServer = "boot.example.com",
	[int]$BootPort = 80,
	[switch]$NoReproducible
)

$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$out = Join-Path $root 'out'
New-Item -ItemType Directory -Force -Path $out | Out-Null

Write-Host "Building Docker image ipxe-builder ..."
docker build -t ipxe-builder `
	--file "$root/Dockerfile" `
	"$root"

Write-Host "Running build container ..."
docker run --rm `
	-e IPXE_REPO_URL=$RepoUrl `
	-e IPXE_REF=$Ref `
	-e BOOT_SERVER=$BootServer `
	-e BOOT_PORT=$BootPort `
	-e REPRODUCIBLE=$([bool]$NoReproducible ? 0 : 1) `
	-v "${root}/config:/build/config:ro" `
	-v "${out}:/out" `
	ipxe-builder

Write-Host "Build artifacts:" -ForegroundColor Cyan
Get-ChildItem $out | ForEach-Object { $_.FullName }
if (Test-Path (Join-Path $out 'SHA256SUMS')) {
  Write-Host "SHA256 sums:" -ForegroundColor Cyan
  Get-Content (Join-Path $out 'SHA256SUMS')
}

Write-Host "Build complete. Artifacts are in: $out"
