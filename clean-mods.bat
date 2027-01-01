@echo off
setlocal enabledelayedexpansion
title Clean Unnecessary Minecraft Mods (v3.0.0-horror)

echo ============================================================
echo   Auto-clean old and unnecessary mods (keep AmbientSounds,
echo   PresenceFootsteps, Simple Voice Chat, player-animation-lib)
echo ============================================================
echo.

set "DEFAULT_DIR="
if exist "D:\Minecraft\game\mods" set "DEFAULT_DIR=D:\Minecraft\game"
if "%DEFAULT_DIR%"=="" if exist "%APPDATA%\.minecraft\mods" set "DEFAULT_DIR=%APPDATA%\.minecraft"
if "%DEFAULT_DIR%"=="" set "DEFAULT_DIR=%APPDATA%\.minecraft"

set /p "GAME_DIR=Game folder [%DEFAULT_DIR%] (Enter = default): "
if "%GAME_DIR%"=="" set "GAME_DIR=%DEFAULT_DIR%"
set "GAME_DIR=%GAME_DIR:"=%"

if not exist "%GAME_DIR%\mods" (
    echo [ERROR] Folder not found: "%GAME_DIR%\mods"
    pause
    exit /b 1
)

echo.
echo Cleaning "%GAME_DIR%" ...
echo (Make sure Minecraft is CLOSED before running!)
echo.

set /a DEL_COUNT=0
set /a LOCK_COUNT=0

for %%F in (
    "ForgeConfigAPIPort-v8.0.2-1.20.1-Fabric.jar"
    "sound-physics-remastered-fabric-1.20.1-1.4.12.jar"
    "lambdynamiclights-4.1.3+1.20.1.jar"
    "fabric-seasons-2.4.2-BETA+1.20.jar"
    "skinlayers3d-fabric-1.8.1-mc1.20.1.jar"
    "BetterAnimationsCollection-v8.0.0-1.20.1-Fabric.jar"
    "notenoughanimations-fabric-1.10.1-mc1.20.1.jar"
    "continuity-3.0.0+1.20.1.jar"
    "Craftify-1.20.1-1.16.0-fabric.jar"
    "SimpleDiscordRichPresence-fabric-4.0.3-build.40+mc1.20.1.jar"
    "do_a_barrel_roll-fabric-3.6.1+1.20.1.jar"
    "firstperson-fabric-2.5.0-mc1.20.1.jar"
    "XaerosWorldMap_1.39.9_Fabric_1.20.jar"
    "common-networking-fabric-1.0.5-1.20.1.jar"
) do (
    if exist "%GAME_DIR%\mods\%%~F" (
        del /f /q "%GAME_DIR%\mods\%%~F" 2>nul
        if exist "%GAME_DIR%\mods\%%~F" (
            echo [LOCKED - close Minecraft!] mods\%%~F
            set /a LOCK_COUNT+=1
        ) else (
            echo [DELETED] mods\%%~F
            set /a DEL_COUNT+=1
        )
    )
)

for %%R in (
    "loadingbackgrounds-medieval 3.0.zip"
    "MedievalMusic.zip"
) do (
    if exist "%GAME_DIR%\resourcepacks\%%~R" (
        del /f /q "%GAME_DIR%\resourcepacks\%%~R" 2>nul
        if exist "%GAME_DIR%\resourcepacks\%%~R" (
            echo [LOCKED - close Minecraft!] resourcepacks\%%~R
            set /a LOCK_COUNT+=1
        ) else (
            echo [DELETED] resourcepacks\%%~R
            set /a DEL_COUNT+=1
        )
    )
)

echo.
echo ============================================================
echo   Deleted: !DEL_COUNT!   |   Locked: !LOCK_COUNT!
if !LOCK_COUNT! gtr 0 (
    echo   Close Minecraft and run this file again!
) else (
    echo   ALL DONE! You can launch Minecraft now.
)
echo ============================================================
echo.
pause