param([string]$GameDir = "")
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if (-not $GameDir) {
    $GameDir = if (Test-Path "D:\Minecraft\game") { "D:\Minecraft\game" } else { "$env:APPDATA\.minecraft" }
    $inp = Read-Host "Papka igry [$GameDir] (Enter - ostavit)"
    if ($inp -and $inp.Trim()) { $GameDir = $inp.Trim() }
}
$modsDir = Join-Path $GameDir "mods"
New-Item -ItemType Directory -Force -Path $modsDir | Out-Null

# Delete conflicting old ForgeConfigAPIPort 8.0.2
$old = Join-Path $modsDir "ForgeConfigAPIPort-v8.0.2-1.20.1-Fabric.jar"
if (Test-Path $old) {
    Remove-Item -LiteralPath $old -Force
    Write-Host "UDALEN: ForgeConfigAPIPort-v8.0.2-1.20.1-Fabric.jar" -ForegroundColor Yellow
}

$headers = @{ "User-Agent" = "fantasy-horror-updater/1.0" }
$manifest = Invoke-RestMethod -Uri "https://raw.githubusercontent.com/softyoga/minecraft-fantasy-plus-plus/main/horror-update-manifest.json" -Headers $headers -TimeoutSec 20
$i = 0
foreach ($m in $manifest) {
    $i++
    $dest = Join-Path $modsDir $m.file
    if ((Test-Path $dest) -and ((Get-FileHash $dest -Algorithm SHA1).Hash.ToLower() -eq $m.sha1.ToLower())) {
        Write-Host "[$i/$($manifest.Count)] SKIP: $($m.file)" -ForegroundColor DarkGray
        continue
    }
    Write-Host "[$i/$($manifest.Count)] Downloading $($m.file)..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $m.url -OutFile $dest -Headers $headers -UseBasicParsing -TimeoutSec 120
}
Write-Host "`nGOTOVO! Vse 20 novyh modov ustanovleny, staryi ForgeConfigAPIPort 8.0.2 udalen!" -ForegroundColor Green