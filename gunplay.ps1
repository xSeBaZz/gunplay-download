# Gunplay on this PC: installs it, or updates it if it is here already. For Windows.
#
# What it does, and nothing else:
#   1. Fetches the installer from this repository that fits this PC and runs it:
#      install.ps1        if Gunplay is in the official Minecraft Launcher
#      install-prism.ps1  otherwise (it also gets Prism Launcher if that is missing)
#      Each says at its top what it does. No other Minecraft and no account is touched.
#   2. Leaves small things behind, so that "oppdater gunplay" is enough the next time:
#      - "Oppdater Gunplay.cmd" on the desktop: double-click it to update
#      - %APPDATA%\Gunplay\gunplay.ps1: a copy of this script, which the file above runs
#      - only if Claude Code or Codex is used here: a short text file called a skill, that tells
#        it what "oppdater gunplay" means (.claude\skills\oppdater-gunplay and .agents\skills\oppdater-gunplay
#        in the user's folder)
#      It says which of them it made. Nothing runs by itself, now or later.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File gunplay.ps1            install or update
#   powershell -NoProfile -ExecutionPolicy Bypass -File gunplay.ps1 -NoWords   the same without 2
#   powershell -NoProfile -ExecutionPolicy Bypass -File gunplay.ps1 -Forget    take 2 away again
param(
    [switch]$NoWords,
    [switch]$Forget,
    [string]$Data,                                      # Prism's folder, if it is a portable one
    [string]$Source = "https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main"
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$utf8 = New-Object System.Text.UTF8Encoding($false)

$own = Join-Path $env:APPDATA 'Gunplay'
$copy = Join-Path $own 'gunplay.ps1'
$portable = Join-Path $own 'prism-folder.txt'           # only there if a portable Prism was named
$userHome = [Environment]::GetFolderPath('UserProfile')
$desktop = [Environment]::GetFolderPath('Desktop')
$button = if ($desktop) { Join-Path $desktop 'Oppdater Gunplay.cmd' }
$claude = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $userHome '.claude' }
$ours = 'gunplay-download'                              # stands in every file of ours

function Mine($file) { return (Test-Path -LiteralPath $file) -and [IO.File]::ReadAllText($file).Contains($ours) }
function Leave($file, $text, $what) {                   # never over a file somebody else made
    if ((Test-Path -LiteralPath $file) -and -not (Mine $file)) { Write-Host "  left alone, not ours: $file"; return }
    $null = New-Item -ItemType Directory -Force -Path (Split-Path $file)
    [IO.File]::WriteAllText($file, $text, $utf8)
    Write-Host "  $what"
    Write-Host "    $file"
}

# (each place where an AI on this PC keeps such texts, and whether that AI is used here)
$skills = @(
    @{ Name = 'Claude Code'; Used = (Test-Path -LiteralPath $claude); File = (Join-Path $claude 'skills/oppdater-gunplay/SKILL.md') },
    @{ Name = 'Codex'; Used = (Test-Path -LiteralPath (Join-Path $userHome '.codex')); File = (Join-Path $userHome '.agents/skills/oppdater-gunplay/SKILL.md') }
)

if ($Forget) {
    foreach ($file in @($button, $copy) + $skills.File) {
        if ($file -and (Mine $file)) { Remove-Item -LiteralPath $file; Write-Host "Removed $file" }
    }
    if (Test-Path -LiteralPath $portable) { Remove-Item -LiteralPath $portable }
    foreach ($folder in @($own) + ($skills.File | Split-Path)) {
        if ((Test-Path -LiteralPath $folder) -and -not (Get-ChildItem -LiteralPath $folder -Force)) { Remove-Item -LiteralPath $folder }
    }
    Write-Host "Gunplay itself is still installed."
    return
}

if (-not $Data -and (Test-Path -LiteralPath $portable)) { $Data = [IO.File]::ReadAllText($portable).Trim() }
$Data = "$Data".TrimEnd('\', '/')
$shell = (Get-Process -Id $PID).Path
$temp = Join-Path ([IO.Path]::GetTempPath()) ("gunplay-run-" + [Guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $temp

function Get-Script($name) {
    $to = Join-Path $temp $name
    if (Test-Path -LiteralPath $Source) { Copy-Item -LiteralPath (Join-Path $Source $name) -Destination $to }
    else { Invoke-WebRequest -Uri "$Source/$name" -OutFile $to -UseBasicParsing }
    return $to
}
function Run($name, $more) {
    & $shell -NoProfile -ExecutionPolicy Bypass -File (Get-Script $name) -Source $Source @more
    if ($LASTEXITCODE -ne 0) { throw "Gunplay was not installed or updated. The reason stands above." }
}

try {
    $prismArgs = @()
    if ($Data) { $prismArgs += '-Data', $Data }
    $official = Join-Path $env:APPDATA '.minecraft-gunplay/mods'
    if ((Test-Path -LiteralPath $official) -and (Get-ChildItem -LiteralPath $official -Filter 'gunplay-*.jar')) {
        Run 'install.ps1' @()
        $prismData = if ($Data) { $Data } elseif ($env:PRISMLAUNCHER_DATA_DIR) { $env:PRISMLAUNCHER_DATA_DIR } else { Join-Path $env:APPDATA 'PrismLauncher' }
        if (Test-Path -LiteralPath $prismData) { Run 'install-prism.ps1' ($prismArgs + '-UpdateOnly') }
    }
    else { Run 'install-prism.ps1' $prismArgs }

    if (-not $NoWords) {
        Write-Host ""
        Write-Host "So that the next update is easy, these small files are on this PC now:"
        $null = New-Item -ItemType Directory -Force -Path $own
        Copy-Item -LiteralPath (Get-Script 'gunplay.ps1') -Destination $copy -Force
        if ($Data) { [IO.File]::WriteAllText($portable, $Data, $utf8) }
        if ($button) {
            $lines = '@echo off', 'rem Made by gunplay.ps1 from github.com/xSeBaZz/gunplay-download',
                'title Oppdater Gunplay', 'powershell -NoProfile -ExecutionPolicy Bypass -File "%APPDATA%\Gunplay\gunplay.ps1"', 'pause', ''
            Leave $button ($lines -join "`r`n") 'On the desktop, double-click to update:'
        }
        $skill = @'
---
name: oppdater-gunplay
description: Updates the Minecraft mod Gunplay on this PC. Use when the user writes "oppdater gunplay" or "update gunplay", or asks for the newest version of Gunplay.
---
Made by gunplay.ps1 from https://github.com/xSeBaZz/gunplay-download (it can be deleted at any time).

The user wants the newest Gunplay, the same version as their friends. Answer in their language, briefly.

1. If Minecraft or its launcher (`prismlauncher`, `MinecraftLauncher`) is running, ask the user to close it. Do not close it yourself.
2. Run the updater (from PowerShell):
   `powershell -NoProfile -ExecutionPolicy Bypass -File "$env:APPDATA\Gunplay\gunplay.ps1"`
   It says at its top what it does. It replaces only the Gunplay and Fabric API files of the Gunplay profile.
3. Say which version they have now (the line "Gunplay x.y.z"), and that they can start "Gunplay" in the launcher. If it stops, show its message and do not work around it.

Change no other Minecraft, and never ask for a password.
'@
        foreach ($s in $skills) {
            if ($s.Used) { Leave $s.File $skill.Replace("`r`n", "`n") "For $($s.Name), so that it knows the words ""oppdater gunplay"":" }
        }
        Write-Host "Nothing runs by itself. To take them away: gunplay.ps1 -Forget"
    }
} finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
