param(
    [string]$GameDir = ""
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host "=== Fantasy++ 1.4.1 (Fabric 1.20.1) + High-FPS Shaders Installer ===" -ForegroundColor Cyan

# Auto-detect game folder
if (-not $GameDir) {
    if (Test-Path "D:\Minecraft\game") {
        $GameDir = "D:\Minecraft\game"
    } elseif (Test-Path "$env:APPDATA\.minecraft") {
        $GameDir = "$env:APPDATA\.minecraft"
    } else {
        $GameDir = "$env:APPDATA\.minecraft"
    }
    $inputDir = Read-Host "Папка игры [$GameDir] (Enter - оставить)"
    if ($inputDir.Trim()) { $GameDir = $inputDir.Trim() }
}

New-Item -ItemType Directory -Force -Path $GameDir | Out-Null
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$mrpack = Join-Path $scriptDir "Fantasy++-1.4.1.mrpack"
$headers = @{ "User-Agent" = "minecraft-fantasy-plus-plus-installer/1.0" }

# Fallback: download .mrpack from Modrinth if running standalone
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
Write-Host "Сборка: $($idx.name) $($idx.versionId) | MC $mcVer | Fabric $fabricVer | Файлов: $($idx.files.Count)" -ForegroundColor Green

# Extract overrides
Write-Host "Распаковка конфигов и overrides..."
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

# Download mods/packs with SHA-1 check
$total = $idx.files.Count
$i = 0; $ok = 0; $skip = 0; $fail = 0
foreach ($f in $idx.files) {
    $i++
    if ($f.env -and $f.env.client -eq "unsupported") { continue }
    $dest = Join-Path $GameDir ($f.path.Replace("/", "\"))
    $parent = Split-Path -Parent $dest
    if (-not (Test-Path $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    $sha1 = $f.hashes.sha1
    if ((Test-Path $dest) -and $sha1) {
        if ((Get-FileHash $dest -Algorithm SHA1).Hash.ToLower() -eq $sha1.ToLower()) {
            $skip++; continue
        }
    }
    $done = $false
    foreach ($u in $f.downloads) {
        try {
            Write-Progress -Activity "Загрузка модов Fantasy++" -Status "[$i/$total] $(Split-Path -Leaf $dest)" -PercentComplete (($i/$total)*100)
            Invoke-WebRequest -Uri $u -OutFile $dest -Headers $headers -UseBasicParsing -TimeoutSec 40
            if (-not $sha1 -or (Get-FileHash $dest -Algorithm SHA1).Hash.ToLower() -eq $sha1.ToLower()) {
                $ok++; $done = $true; break
            }
        } catch {}
    }
    if (-not $done) {
        $fail++
        Write-Warning "Не удалось скачать: $($f.path)"
    }
}
Write-Progress -Activity "Загрузка модов Fantasy++" -Completed
Write-Host "Моды: скачано=$ok, уже было=$skip, ошибок=$fail" -ForegroundColor Green

# Download extra high-FPS shaders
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

# Copy optimized configs if present in repo
$cfgSrc = Join-Path $scriptDir "configs"
if (Test-Path "$cfgSrc\iris.properties") {
    New-Item -ItemType Directory -Force -Path "$GameDir\config" | Out-Null
    Copy-Item "$cfgSrc\iris.properties" "$GameDir\config\iris.properties" -Force
}
if (Test-Path "$cfgSrc\MakeUp-UltraFast-9.6c.zip.txt") {
    Copy-Item "$cfgSrc\MakeUp-UltraFast-9.6c.zip.txt" "$spDir\MakeUp-UltraFast-9.6c.zip.txt" -Force
}
if ((Test-Path "$cfgSrc\options.txt") -and -not (Test-Path "$GameDir\options.txt")) {
    Copy-Item "$cfgSrc\options.txt" "$GameDir\options.txt" -Force
}

Write-Host "`nГОТОВО! Выберите версию '$profId' в лаунчере, выделите 6144 МБ ОЗУ и запускайте!" -ForegroundColor Cyan
