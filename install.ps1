param(
    [string]$GameDir = ""
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host "=== Fantasy++ Custom v2.0 (168 mods + GGTU + Shaders, Fabric 1.20.1) ===" -ForegroundColor Cyan

if (-not $GameDir) {
    if (Test-Path "D:\Minecraft\game") {
        $GameDir = "D:\Minecraft\game"
    } else {
        $GameDir = "$env:APPDATA\.minecraft"
    }
    $inputDir = Read-Host "Papka igry [$GameDir] (Enter - ostavit)"
    if ($inputDir -and $inputDir.Trim()) { $GameDir = $inputDir.Trim() }
}

New-Item -ItemType Directory -Force -Path $GameDir | Out-Null
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$mrpack = Join-Path $scriptDir "Fantasy++-Custom-168-mods.mrpack"
if (-not (Test-Path $mrpack)) {
    $mrpack = Join-Path $scriptDir "Fantasy++-1.4.1.mrpack"
}
$headers = @{ "User-Agent" = "minecraft-fantasy-plus-plus-installer/2.0" }

if (-not (Test-Path $mrpack)) {
    Write-Host "Skachivayu Fantasy++-Custom-168-mods.mrpack s GitHub..." -ForegroundColor Yellow
    $mrpack = Join-Path $env:TEMP "Fantasy++-Custom-168-mods.mrpack"
    Invoke-WebRequest -Uri "https://github.com/softyoga/minecraft-fantasy-plus-plus/raw/main/Fantasy%2B%2B-Custom-168-mods.mrpack" -OutFile $mrpack -Headers $headers -UseBasicParsing -TimeoutSec 60
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($mrpack)
$idxEntry = $zip.GetEntry("modrinth.index.json")
$sr = New-Object System.IO.StreamReader($idxEntry.Open(), [System.Text.Encoding]::UTF8)
$idx = $sr.ReadToEnd() | ConvertFrom-Json
$sr.Close()

$mcVer = $idx.dependencies.minecraft
$fabricVer = $idx.dependencies.'fabric-loader'
Write-Host ("Sborka: {0} {1} | MC {2} | Fabric {3} | Failov: {4}" -f $idx.name, $idx.versionId, $mcVer, $fabricVer, $idx.files.Count) -ForegroundColor Green

# Clean old conflicting mods if updating an existing folder
$modsDir = Join-Path $GameDir "mods"
New-Item -ItemType Directory -Force -Path $modsDir | Out-Null
foreach ($rem in @("firstperson-fabric-2.5.0-mc1.20.1.jar", "XaerosWorldMap_1.39.9_Fabric_1.20.jar", "common-networking-fabric-1.0.5-1.20.1.jar")) {
    $rp = Join-Path $modsDir $rem
    if (Test-Path $rp) {
        Remove-Item -LiteralPath $rp -Force
        Write-Host "Udalen staryi/konfliktnyi mod: $rem" -ForegroundColor Yellow
    }
}

# Extract all overrides (configs, shader settings, options.txt)
Write-Host "Raspakovka konfigov (overrides)..." -ForegroundColor Cyan
foreach ($entry in $zip.Entries) {
    foreach ($prefix in @("overrides/", "client-overrides/")) {
        if ($entry.FullName.StartsWith($prefix) -and -not $entry.FullName.EndsWith("/")) {
            $rel = $entry.FullName.Substring($prefix.Length).Replace("/", "\")
            $dest = Join-Path $GameDir $rel
            $parent = Split-Path -Parent $dest
            if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $dest, $true)
        }
    }
}
$zip.Dispose()

# Download exact 176 files (168 mods + 3 shaders + 5 resourcepacks) with SHA-1 verification
$total = $idx.files.Count
$i = 0; $ok = 0; $skip = 0; $fail = 0
foreach ($f in $idx.files) {
    $i++
    if ($f.env -and $f.env.client -eq "unsupported") { continue }
    $leaf = Split-Path -Leaf $f.path
    $dest = Join-Path $GameDir ($f.path.Replace("/", "\"))
    $parent = Split-Path -Parent $dest
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    $sha1 = $f.hashes.sha1
    if ((Test-Path $dest) -and $sha1 -and ((Get-FileHash $dest -Algorithm SHA1).Hash.ToLower() -eq $sha1.ToLower())) {
        $skip++
        continue
    }
    $done = $false
    foreach ($u in $f.downloads) {
        try {
            Write-Progress -Activity "Zagruzka modov, sheiderov i resurs-pakov" -Status "[$i/$total] $leaf" -PercentComplete (($i / $total) * 100)
            Invoke-WebRequest -Uri $u -OutFile $dest -Headers $headers -UseBasicParsing -TimeoutSec 60
            if (-not $sha1 -or ((Get-FileHash $dest -Algorithm SHA1).Hash.ToLower() -eq $sha1.ToLower())) {
                $ok++
                $done = $true
                break
            }
        } catch {
            Write-Warning "Retry $leaf : $($_.Exception.Message)"
        }
    }
    if (-not $done) {
        $fail++
        Write-Warning "NE UDALOS SKACHAT: $($f.path)"
    }
}
Write-Progress -Activity "Zagruzka modov, sheiderov i resurs-pakov" -Completed
Write-Host ("Faily: skachano={0}, uzhe bylo={1}, oshibok={2}" -f $ok, $skip, $fail) -ForegroundColor Green

# Copy latest configs from repo/configs if present
$cfgSrc = Join-Path $scriptDir "configs"
if (Test-Path $cfgSrc) {
    New-Item -ItemType Directory -Force -Path "$GameDir\config" | Out-Null
    New-Item -ItemType Directory -Force -Path "$GameDir\shaderpacks" | Out-Null
    foreach ($pair in @(
        @("iris.properties", "$GameDir\config\iris.properties"),
        @("sodium-options.json", "$GameDir\config\sodium-options.json"),
        @("resolutionscaler.json", "$GameDir\config\resolutionscaler.json"),
        @("MakeUp-UltraFast-9.6c.zip.txt", "$GameDir\shaderpacks\MakeUp-UltraFast-9.6c.zip.txt"),
        @("options.txt", "$GameDir\options.txt")
    )) {
        $s = Join-Path $cfgSrc $pair[0]
        if (Test-Path $s) { Copy-Item -LiteralPath $s -Destination $pair[1] -Force }
    }
}

# Install Fabric Loader profile JSON
$profId = "fabric-loader-$fabricVer-$mcVer"
$verDir = Join-Path $GameDir "versions\$profId"
New-Item -ItemType Directory -Force -Path $verDir | Out-Null
Invoke-WebRequest -Uri "https://meta.fabricmc.net/v2/versions/loader/$mcVer/$fabricVer/profile/json" -OutFile (Join-Path $verDir "$profId.json") -Headers $headers -UseBasicParsing -TimeoutSec 30
Write-Host "Profil Fabric ustanovlen: $profId" -ForegroundColor Green

Write-Host ""
Write-Host "GOTOVO! Vyberite '$profId' v launchere, vydelite 6144 MB OZU i zapuskayte!" -ForegroundColor Cyan