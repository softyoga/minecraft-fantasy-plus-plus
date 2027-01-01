param([string]$GameDir = "")
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if (-not $GameDir) {
    $GameDir = if (Test-Path "D:\Minecraft\game") { "D:\Minecraft\game" } else { "$env:APPDATA\.minecraft" }
    $inp = Read-Host "Papka igry [$GameDir] (Enter - ostavit)"
    if ($inp -and $inp.Trim()) { $GameDir = $inp.Trim() }
}
$modsDir = Join-Path $GameDir "mods"
$rpDir = Join-Path $GameDir "resourcepacks"
New-Item -ItemType Directory -Force -Path $modsDir, $rpDir | Out-Null

# Delete replaced ForgeConfigAPIPort 8.0.2 + unnecessary FPS-eating bloat mods
$removeMods = @(
    "ForgeConfigAPIPort-v8.0.2-1.20.1-Fabric.jar",
    "sound-physics-remastered-fabric-1.20.1-1.4.12.jar",
    "lambdynamiclights-4.1.3+1.20.1.jar",
    "fabric-seasons-2.4.2-BETA+1.20.jar",
    "skinlayers3d-fabric-1.8.1-mc1.20.1.jar",
    "BetterAnimationsCollection-v8.0.0-1.20.1-Fabric.jar",
    "notenoughanimations-fabric-1.10.1-mc1.20.1.jar",
    "continuity-3.0.0+1.20.1.jar",
    "Craftify-1.20.1-1.16.0-fabric.jar",
    "SimpleDiscordRichPresence-fabric-4.0.3-build.40+mc1.20.1.jar",
    "do_a_barrel_roll-fabric-3.6.1+1.20.1.jar"
)
foreach ($fn in $removeMods) {
    $p = Join-Path $modsDir $fn
    if (Test-Path $p) {
        Remove-Item -LiteralPath $p -Force
        Write-Host "UDALEN mod: $fn" -ForegroundColor Yellow
    }
}

foreach ($rp in @("loadingbackgrounds-medieval 3.0.zip", "MedievalMusic.zip")) {
    $p = Join-Path $rpDir $rp
    if (Test-Path $p) {
        Remove-Item -LiteralPath $p -Force
        Write-Host "UDALEN resourcepack: $rp" -ForegroundColor Yellow
    }
}

$headers = @{ "User-Agent" = "fantasy-horror-updater/2.0" }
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
Write-Host ""
Write-Host ("GOTOVO! V mods seichas: {0} failov (AmbientSounds, PresenceFootsteps, voicechat ostavleny)." -f (Get-ChildItem $modsDir -Filter "*.jar").Count) -ForegroundColor Green