# Gunplay on this PC: installs it, or updates it if it is here already. For Windows,
# with the ordinary Minecraft Launcher or with Prism Launcher.
#
# What it does, and nothing else:
#   1. Looks for Gunplay in the ordinary Minecraft Launcher's folders (.minecraft, .minecraft-gunplay
#      and the folders of the launcher's own entries) and in Prism Launcher's instances, if Prism is here.
#   2. Found: swaps the old Gunplay file for the newest, checked by its SHA-256. Worlds, settings and
#      other mods stay as they are.
#      Not found: installs it for the launcher you use, by running install.ps1 (the ordinary launcher)
#      or install-prism.ps1 (Prism) from this repository; each says at its top what it does.
#      Prism Launcher itself is only installed if you ask for it with -Launcher prism.
#   3. Leaves small things behind, so that "oppdater gunplay" is enough the next time:
#      - "Oppdater Gunplay.cmd" on the desktop: double-click it to update
#      - %APPDATA%\Gunplay\gunplay.ps1: a copy of this script, which the file above runs
#        (it fetches the newest one of itself first)
#      - only if Claude Code or Codex is used here: a short text file called a skill, that tells
#        it what "oppdater gunplay" means (.claude\skills\oppdater-gunplay and
#        .agents\skills\oppdater-gunplay in the user's folder)
#      It says which of them it made. Nothing runs by itself, now or later.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File gunplay.ps1            install or update
#      -Launcher official / -Launcher prism    where to install it, if it is not here yet
#      -NoWords                                without 3
#      -Forget                                 take 3 away again
param(
    [string]$Launcher,                                  # official or prism
    [switch]$NoWords,
    [switch]$Forget,
    [switch]$Newest,                                    # (this is the newest script: do not fetch it again)
    [string]$Data,                                      # Prism's folder, if it is a portable one
    [string]$Source = "https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main"
)
$ErrorActionPreference = 'Stop'
if ($Launcher -and $Launcher -notin 'official', 'prism') { throw "-Launcher is official or prism." }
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

# What a mod file says it is: @{ id; version }, or nothing if it cannot be read
function About($jar) {
    try {
        $zip = [IO.Compression.ZipFile]::OpenRead($jar)
        try {
            $entry = $zip.GetEntry('fabric.mod.json')
            if (-not $entry) { return }
            $reader = New-Object IO.StreamReader($entry.Open())
            $text = $reader.ReadToEnd()
            $reader.Dispose()
            if ($text -match '"id"\s*:\s*"([^"]+)"') { $id = $Matches[1] } else { return }
            $version = if ($text -match '"version"\s*:\s*"(\d+\.\d+\.\d+)') { [version]$Matches[1] }
            return @{ id = $id; version = $version }
        } finally { $zip.Dispose() }
    } catch { }
}
# The Gunplay files in a mods folder: by what they say they are, whatever they are called
function Gunplays($mods) {
    if (-not (Test-Path -LiteralPath $mods)) { return }
    foreach ($f in Get-ChildItem -LiteralPath $mods -File | Where-Object { $_.Name -match '\.jar$' }) {
        $about = About $f.FullName
        if ($f.Name -match '^gunplay-\d' -or ($about -and $about.id -eq 'gunplay')) {
            [pscustomobject]@{ File = $f.FullName; Version = $(if ($about) { $about.version }) }
        }
    }
}
function Same($a, $b) { return [IO.Path]::GetFullPath($a).TrimEnd('\', '/') -eq [IO.Path]::GetFullPath($b).TrimEnd('\', '/') }

$script:fetched = @{}
function Get-File($f) {                                 # one of the files in latest.json, checked, once
    if (-not $script:fetched[$f.name]) {
        $to = Join-Path $temp $f.name
        if (Test-Path -LiteralPath $f.url) { Copy-Item -LiteralPath $f.url -Destination $to }
        else { Invoke-WebRequest -Uri $f.url -OutFile $to -UseBasicParsing }
        $hash = (Get-FileHash -LiteralPath $to -Algorithm SHA256).Hash
        if ($hash -ne $f.sha256) { throw "$($f.name) is not the file it should be (SHA-256 $hash). Nothing was changed." }
        $script:fetched[$f.name] = $to
    }
    return $script:fetched[$f.name]
}
# Only the Gunplay file is swapped. Fabric API is added if there is none; one that is there stays.
function Swap($mods) {
    $gunplay = $latest.files | Where-Object { $_.name -like 'gunplay-*' }
    $api = $latest.files | Where-Object { $_.name -like 'fabric-api-*' }
    $new = Get-File $gunplay
    $hasApi = Get-ChildItem -LiteralPath $mods -File | Where-Object { $_.Name -match '\.jar$' } |
        Where-Object { $_.Name -like 'fabric-api-*' -or (About $_.FullName).id -eq 'fabric-api' }
    if (-not $hasApi) { $newApi = Get-File $api }
    foreach ($old in Gunplays $mods) {
        try { Remove-Item -LiteralPath $old.File -Force }
        catch { throw "Could not replace $($old.File). Is Minecraft open? Close the game and run this again." }
    }
    Copy-Item -LiteralPath $new -Destination $mods
    if (-not $hasApi) { Copy-Item -LiteralPath $newApi -Destination $mods }
}

try {
    # the copy on this PC may be old: let the newest one do the work
    if (-not $Newest -and $PSCommandPath -and (Same $PSCommandPath $copy)) {
        $more = @('-Newest')
        if ($Launcher) { $more += '-Launcher', $Launcher }
        if ($NoWords) { $more += '-NoWords' }
        if ($Data) { $more += '-Data', $Data }
        Run 'gunplay.ps1' $more
        return
    }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $list = Get-Script 'latest.json'
    $latest = [IO.File]::ReadAllText($list) | ConvertFrom-Json
    $want = [version]$latest.version
    Write-Host "Newest Gunplay: $want"

    # The ordinary launcher: its entries, and the folder each one plays in
    $minecraft = Join-Path $env:APPDATA '.minecraft'
    $ownGame = Join-Path $env:APPDATA '.minecraft-gunplay'
    $entries = @()
    $official = $false
    foreach ($name in 'launcher_profiles.json', 'launcher_profiles_microsoft_store.json') {
        $file = Join-Path $minecraft $name
        if (-not (Test-Path -LiteralPath $file)) { continue }
        $official = $true
        $profiles = ([IO.File]::ReadAllText($file) | ConvertFrom-Json).profiles
        if (-not $profiles) { continue }
        foreach ($p in $profiles.PSObject.Properties) {
            $entries += [pscustomobject]@{
                Key = $p.Name
                Name = $(if ($p.Value.name) { $p.Value.name } else { $p.Value.lastVersionId })
                Game = $(if ($p.Value.gameDir) { $p.Value.gameDir } else { $minecraft })
                Fabric = "$($p.Value.lastVersionId)" -like 'fabric-loader-*'
            }
        }
    }
    $games = @($ownGame, $minecraft) + $entries.Game | Where-Object { $_ } | ForEach-Object { [IO.Path]::GetFullPath($_).TrimEnd('\', '/') } | Sort-Object -Unique

    # Prism Launcher: every instance
    $prismData = if ($Data) { $Data } elseif ($env:PRISMLAUNCHER_DATA_DIR) { $env:PRISMLAUNCHER_DATA_DIR } else { Join-Path $env:APPDATA 'PrismLauncher' }
    $config = Join-Path $prismData 'prismlauncher.cfg'
    $prism = Test-Path -LiteralPath $config
    $prismArgs = @()
    if ($Data) { $prismArgs += '-Data', $Data }
    $instances = @()
    if ($prism) {
        $folder = 'instances'
        $line = [IO.File]::ReadAllLines($config) | Where-Object { $_ -match '^InstanceDir=(.+)$' } | Select-Object -First 1
        if ($line) { $folder = $line.Substring(12).Trim().Trim('"').Replace('\\', '\') }
        if (-not [IO.Path]::IsPathRooted($folder)) { $folder = Join-Path $prismData $folder }
        if (Test-Path -LiteralPath $folder) { $instances = @(Get-ChildItem -LiteralPath $folder -Directory) }
    }

    # Where Gunplay is now
    $places = @()
    foreach ($game in $games) {
        $mods = Join-Path $game 'mods'
        $has = @(Gunplays $mods)
        if ($has) { $places += [pscustomobject]@{ Kind = 'official'; Mods = $mods; Game = $game; Has = $has; Instance = $null } }
    }
    foreach ($i in $instances) {
        foreach ($inner in 'minecraft', '.minecraft') {
            $mods = Join-Path (Join-Path $i.FullName $inner) 'mods'
            $has = @(Gunplays $mods)
            if ($has) { $places += [pscustomobject]@{ Kind = 'prism'; Mods = $mods; Game = $i.Name; Has = $has; Instance = $i.FullName } }
        }
    }

    foreach ($place in $places) {
        $best = $place.Has | Where-Object { $_.Version } | Sort-Object Version -Descending | Select-Object -First 1
        Write-Host ""
        Write-Host "Found Gunplay $(if ($best) { $best.Version }) in $($place.Mods)"
        $start = @($entries | Where-Object { (Same $_.Game $place.Game) -and ($_.Fabric -or $_.Key -eq 'gunplay-mod') })
        $current = $place.Has.Count -eq 1 -and $best -and $best.Version -ge $want
        $entryOk = $place.Kind -eq 'prism' -or $start.Count -gt 0 -or -not (Same $place.Game $ownGame)
        if ($best -and $best.Version -gt $want) { Write-Host "  newer than the one for friends: left as it is"; continue }
        if ($current -and $entryOk) { Write-Host "  this is the newest already" }
        elseif ((Same $place.Game $ownGame) -and ($start.Count -eq 0 -or $start.Key -contains 'gunplay-mod')) { Run 'install.ps1' @() }
        elseif ($place.Instance -and (Test-Path -LiteralPath (Join-Path $place.Instance 'gunplay-installer.txt'))) { Run 'install-prism.ps1' ($prismArgs + '-UpdateOnly') }
        else { Swap $place.Mods; Write-Host "  updated to $want" }
        if ($place.Kind -eq 'prism') { Write-Host "  Start it: Prism Launcher, ""$($place.Game)"", Launch" }
        else {
            $names = ($start | ForEach-Object { """$($_.Name)""" } | Select-Object -Unique) -join ' or '
            if (-not $names) { $names = if (Same $place.Game $ownGame) { '"Gunplay"' } else { 'the same Fabric entry as before' } }
            Write-Host "  Start it: Minecraft Launcher, pick $names next to Play"
        }
    }

    # Not here yet, or not in the launcher that was asked for
    if (-not $places -or ($Launcher -and $places.Kind -notcontains $Launcher)) {
        if (-not $Launcher) {
            if ($official -and $prism) {
                if ([Console]::IsInputRedirected) {
                    throw "Both the Minecraft Launcher and Prism Launcher are used here, and Gunplay is in neither. Ask the person which one they play with, then run this again with -Launcher official or -Launcher prism."
                }
                while ($Launcher -notin 'official', 'prism') {
                    $answer = Read-Host "Which launcher do you play with? 1 = the ordinary Minecraft Launcher, 2 = Prism Launcher"
                    if ($answer -eq '1') { $Launcher = 'official' } elseif ($answer -eq '2') { $Launcher = 'prism' }
                }
            }
            elseif ($official) { $Launcher = 'official' }
            elseif ($prism) { $Launcher = 'prism' }
            else { throw "No Minecraft Launcher was found. Get it from https://www.minecraft.net/download, start it once and log in with your own account, close it, then run this again. (If you would rather use Prism Launcher: -Launcher prism.)" }
        }
        if ($Launcher -eq 'official') { Run 'install.ps1' @() } else { Run 'install-prism.ps1' $prismArgs }
    }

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
   It says at its top what it does. It finds Gunplay in the ordinary Minecraft Launcher or in Prism Launcher and swaps only that file.
3. Say which version they have now and how to start it (the lines "Newest Gunplay" and "Start it"). If it stops, show its message and do not work around it.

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
