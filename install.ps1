param(
    [string]$GameDir = ""
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host "=== Fantasy++ 1.4.1 Custom (168 mods, Fabric 1.20.1) + 100+ FPS Shaders ===" -ForegroundColor Cyan

if (-not $GameDir) {
    if (Test-Path "D:\Minecraft\game") {
        $GameDir = "D:\Minecraft\game"
    } else {
        $GameDir = "$env:APPDATA\.minecraft"
    }
    $inputDir = Read-Host "Папка игры [$GameDir] (Enter - оставить)"
    if ($inputDir.Trim()) { $GameDir = $inputDir.Trim() }
}

New-Item -ItemType Directory -Force -Path $GameDir | Out-Null
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$mrpack = Join-Path $scriptDir "Fantasy++-1.4.1.mrpack"
$headers = @{ "User-Agent" = "minecraft-fantasy-plus-plus-installer/1.1" }

if (-not (Test-Path $mrpack)) {
    Write-Host "Скачиваю Fantasy++-1.4.1.mrpack с Modrinth..." -ForegroundColor Yellow
    $mrpack = Join-Path $env:TEMP "Fantasy++-1.4.1.mrpack"
    $vers = Invoke-RestMethod -Uri "https://api.modrinth.com/v2/project/fantasy-plus-plus/version" -Headers $headers
    $v = $vers | Where-Object { $_.version_number -eq "1.4.1" } | Select-Object -First 1
    if (-not $v) { $v = $vers[0] }
    Invoke-WebRequest -Uri $v.files[0].url -OutFile $mrpack -UseBasicParsing
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($mrpack)
$idxEntry = $zip.GetEntry("modrinth.index.json")
$sr = New-Object System.IO.StreamReader($idxEntry.Open())
$idx = $sr.ReadToEnd() | ConvertFrom-Json
$sr.Close()

$mcVer = $idx.dependencies.minecraft
$fabricVer = $idx.dependencies.'fabric-loader'
Write-Host "База: $($idx.name) $($idx.versionId) | MC $mcVer | Fabric $fabricVer" -ForegroundColor Green

# Extract overrides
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

# Download base mods (skipping removed ones)
$skipNames = @("firstperson-fabric-2.5.0-mc1.20.1.jar", "XaerosWorldMap_1.39.9_Fabric_1.20.jar", "common-networking-fabric-1.0.5-1.20.1.jar")
$total = $idx.files.Count; $i = 0; $ok = 0; $skip = 0; $fail = 0
foreach ($f in $idx.files) {
    $i++
    if ($f.env -and $f.env.client -eq "unsupported") { continue }
    $leaf = Split-Path -Leaf $f.path
    if ($skipNames -contains $leaf) { continue }
    $dest = Join-Path $GameDir ($f.path.Replace("/", "\"))
    $parent = Split-Path -Parent $dest
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    $sha1 = $f.hashes.sha1
    if ((Test-Path $dest) -and $sha1 -and ((Get-FileHash $dest -Algorithm SHA1).Hash.ToLower() -eq $sha1.ToLower())) {
        $skip++; continue
    }
    $done = $false
    foreach ($u in $f.downloads) {
        try {
            Write-Progress -Activity "Загрузка базы Fantasy++" -Status "[$i/$total] $leaf" -PercentComplete (($i/$total)*100)
            Invoke-WebRequest -Uri $u -OutFile $dest -Headers $headers -UseBasicParsing -TimeoutSec 40
            if (-not $sha1 -or (Get-FileHash $dest -Algorithm SHA1).Hash.ToLower() -eq $sha1.ToLower()) {
                $ok++; $done = $true; break
            }
        } catch {}
    }
    if (-not $done) { $fail++; Write-Warning "Не удалось скачать: $($f.path)" }
}
Write-Progress -Activity "Загрузка базы Fantasy++" -Completed
Write-Host "База: скачано=$ok, уже было=$skip, ошибок=$fail" -ForegroundColor Green

# Clean removed mods if updating an existing install
$modsDir = Join-Path $GameDir "mods"
foreach ($rem in $skipNames) {
    $rp = Join-Path $modsDir $rem
    if (Test-Path $rp) { Remove-Item -LiteralPath $rp -Force; Write-Host "Удалён: $rem" -ForegroundColor Yellow }
}

# Install extra mods (JourneyMap, optimization, mobs, skill trees)
$extraSlugs = @(
    "journeymap",
    "common-network",
    "modernfix",
    "moreculling",
    "badoptimizations",
    "krypton",
    "noisium",
    "creeper-overhaul",
    "enderman-overhaul",
    "mutant-monsters",
    "default-skill-trees",
    "attributes",
    "ggtu",
    "neat",
    "jade",
    "regions-unexplored",
    "when-dungeons-arise",
    "towns-and-towers",
    "structory",
    "tierify",
    "necronomicon",
    "majruszs-enchantments",
    "majrusz-library",
    "enchantment-descriptions",
    "bookshelf-lib",
    "extra-enchantments-and-curses"
)
foreach ($slug in $extraSlugs) {
    try {
        $vers = Invoke-RestMethod -Uri "https://api.modrinth.com/v2/project/$slug/version?loaders=%5B%22fabric%22%5D&game_versions=%5B%221.20.1%22%5D" -Headers $headers -TimeoutSec 15
        if (-not $vers) { continue }
        $f = $vers[0].files | Where-Object { $_.primary } | Select-Object -First 1
        if (-not $f) { $f = $vers[0].files[0] }
        $out = Join-Path $modsDir $f.filename
        if (-not (Test-Path $out) -or ((Get-FileHash $out -Algorithm SHA1).Hash.ToLower() -ne $f.hashes.sha1.ToLower())) {
            Invoke-WebRequest -Uri $f.url -OutFile $out -Headers $headers -UseBasicParsing -TimeoutSec 45
            Write-Host "Доп. мод установлен: $($f.filename)" -ForegroundColor Green
        }
    } catch {
        Write-Warning "Ошибка загрузки $slug : $($_.Exception.Message)"
    }
}

# Download high-FPS shaders
$spDir = Join-Path $GameDir "shaderpacks"
New-Item -ItemType Directory -Force -Path $spDir | Out-Null
foreach ($slug in @("makeup-ultra-fast-shaders", "complementary-reimagined")) {
    try {
        $vers = Invoke-RestMethod -Uri "https://api.modrinth.com/v2/project/$slug/version?loaders=%5B%22iris%22%5D&game_versions=%5B%221.20.1%22%5D" -Headers $headers -TimeoutSec 15
        if (-not $vers) { $vers = Invoke-RestMethod -Uri "https://api.modrinth.com/v2/project/$slug/version" -Headers $headers -TimeoutSec 15 }
        $file = $vers[0].files | Where-Object { $_.primary } | Select-Object -First 1
        if (-not $file) { $file = $vers[0].files[0] }
        $out = Join-Path $spDir $file.filename
        Invoke-WebRequest -Uri $file.url -OutFile $out -Headers $headers -UseBasicParsing -TimeoutSec 30
        Write-Host "Шейдер установлен: $($file.filename)" -ForegroundColor Green
    } catch {
        Write-Warning "Ошибка загрузки шейдера $slug : $($_.Exception.Message)"
    }
}

# Install Fabric Loader profile JSON
$profId = "fabric-loader-$fabricVer-$mcVer"
$verDir = Join-Path $GameDir "versions\$profId"
New-Item -ItemType Directory -Force -Path $verDir | Out-Null
Invoke-WebRequest -Uri "https://meta.fabricmc.net/v2/versions/loader/$mcVer/$fabricVer/profile/json" -OutFile (Join-Path $verDir "$profId.json") -Headers $headers -UseBasicParsing
Write-Host "Профиль Fabric установлен: $profId" -ForegroundColor Green

# Copy optimized configs
$cfgSrc = Join-Path $scriptDir "configs"
New-Item -ItemType Directory -Force -Path "$GameDir\config" | Out-Null
if (Test-Path "$cfgSrc\iris.properties") { Copy-Item "$cfgSrc\iris.properties" "$GameDir\config\iris.properties" -Force }
if (Test-Path "$cfgSrc\resolutionscaler.json") { Copy-Item "$cfgSrc\resolutionscaler.json" "$GameDir\config\resolutionscaler.json" -Force }
if (Test-Path "$cfgSrc\sodium-options.json") { Copy-Item "$cfgSrc\sodium-options.json" "$GameDir\config\sodium-options.json" -Force }
if (Test-Path "$cfgSrc\MakeUp-UltraFast-9.6c.zip.txt") { Copy-Item "$cfgSrc\MakeUp-UltraFast-9.6c.zip.txt" "$spDir\MakeUp-UltraFast-9.6c.zip.txt" -Force }
if (Test-Path "$cfgSrc\options.txt") { Copy-Item "$cfgSrc\options.txt" "$GameDir\options.txt" -Force }

Write-Host "`nГОТОВО! Выберите '$profId' в лаунчере, выделите 6144 МБ ОЗУ и запускайте!" -ForegroundColor Cyan
