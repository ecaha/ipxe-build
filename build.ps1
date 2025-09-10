Param(
	[string]$RepoUrl = "https://github.com/ipxe/ipxe.git",
	[string]$Ref = "master"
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
	-v "${root}/config:/build/config:ro" `
	-v "${out}:/out" `
	ipxe-builder

Write-Host "Build complete. Artifacts are in: $out"
