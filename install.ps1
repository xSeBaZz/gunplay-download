# Gunplay installer for Windows and the official Minecraft Launcher.
#
# What it does, and nothing else:
#   1. Reads latest.json from this repository (which files, which versions, their SHA-256).
#   2. Adds Fabric Loader for that Minecraft version to the launcher: one small file from
#      Fabric's own server (meta.fabricmc.net), the same file Fabric's installer writes.
#   3. Makes a game folder of its own (%APPDATA%\.minecraft-gunplay) and puts Gunplay and
#      Fabric API in its mods folder, after checking each file's SHA-256.
#   4. Adds one entry called "Gunplay" to the launcher's list, pointing at that folder.
# Your own worlds, mods and other launcher entries are not touched. It needs no admin rights.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1          install or update
#   powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1 -Undo    take it out again
param(
    [switch]$Undo,
    [string]$Minecraft = (Join-Path $env:APPDATA '.minecraft'),
    [string]$GameDir = (Join-Path $env:APPDATA '.minecraft-gunplay'),
    [string]$Source = "https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main"
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$key = 'gunplay-mod'                                   # our entry in the launcher's list
$entry = '"' + $key + '"\s*:\s*\{[^{}]*\}'             # (it holds no braces, so this finds all of it)
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Fetch($url, $to) {
    if (Test-Path -LiteralPath $url) { Copy-Item -LiteralPath $url -Destination $to -Force }
    else { Invoke-WebRequest -Uri $url -OutFile $to -UseBasicParsing }
}

$lists = @('launcher_profiles.json', 'launcher_profiles_microsoft_store.json') |
    ForEach-Object { Join-Path $Minecraft $_ } | Where-Object { Test-Path -LiteralPath $_ }
if (-not $lists) {
    throw "No Minecraft Launcher list found in $Minecraft. Install the Minecraft Launcher, start it once and log in, then run this again. With another launcher (Prism, Modrinth, CurseForge) follow the manual steps in the README."
}
if (Get-Process -Name 'MinecraftLauncher', 'Minecraft' -ErrorAction SilentlyContinue) {
    throw "The Minecraft Launcher is open. Close it (and the game), then run this again: the launcher overwrites its list when it closes."
}

# The launcher's list, with our entry taken out. Checked to be sound before anything is written.
function Without($text) {
    $t = [regex]::Replace($text, '\s*' + $entry + '\s*,', '')        # first or in the middle
    return [regex]::Replace($t, ',?\s*' + $entry, '')                # last or alone
}
function Save($file, $text) {
    $null = $text | ConvertFrom-Json                   # stops here if the result would not be sound
    $backup = "$file.before-gunplay"
    if (-not (Test-Path -LiteralPath $backup)) { Copy-Item -LiteralPath $file -Destination $backup }
    [IO.File]::WriteAllText($file, $text, $utf8)
}

if ($Undo) {
    foreach ($file in $lists) {
        $text = [IO.File]::ReadAllText($file)
        if ($text -match $entry) { Save $file (Without $text); Write-Host "Removed the Gunplay entry from $file" }
    }
    Write-Host "Left in place: $GameDir (your Gunplay worlds and settings; delete the folder if you do not want them)"
    Write-Host "and the Fabric files in the versions folder of $Minecraft (they do nothing by themselves)."
    exit 0
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ("gunplay-" + [Guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $temp
try {
    $list = Join-Path $temp 'latest.json'
    Fetch "$Source/latest.json" $list
    $latest = [IO.File]::ReadAllText($list) | ConvertFrom-Json
    Write-Host "Gunplay $($latest.version) for Minecraft $($latest.minecraft), Fabric Loader $($latest.loader)"

    # every file first, checked, before anything on this computer is changed
    foreach ($f in $latest.files) {
        Fetch $f.url (Join-Path $temp $f.name)
        $hash = (Get-FileHash -LiteralPath (Join-Path $temp $f.name) -Algorithm SHA256).Hash
        if ($hash -ne $f.sha256) { throw "$($f.name) is not the file it should be (SHA-256 $hash). Nothing was installed." }
        Write-Host "  checked $($f.name)"
    }
    $version = "fabric-loader-$($latest.loader)-$($latest.minecraft)"
    $versionFile = Join-Path (Join-Path (Join-Path $Minecraft 'versions') $version) "$version.json"
    if (-not (Test-Path -LiteralPath $versionFile)) {
        Fetch "https://meta.fabricmc.net/v2/versions/loader/$($latest.minecraft)/$($latest.loader)/profile/json" (Join-Path $temp "$version.json")
        $fabric = [IO.File]::ReadAllText((Join-Path $temp "$version.json")) | ConvertFrom-Json
        if ($fabric.id -ne $version) { throw "Fabric's server did not give $version. Nothing was installed." }
        $null = New-Item -ItemType Directory -Force -Path (Split-Path $versionFile)
        Copy-Item -LiteralPath (Join-Path $temp "$version.json") -Destination $versionFile
        Write-Host "  added $version to the launcher"
    }

    # the mods, in the game folder that is Gunplay's own
    $mods = Join-Path $GameDir 'mods'
    $null = New-Item -ItemType Directory -Force -Path $mods
    Get-ChildItem -LiteralPath $mods -File | Where-Object { $_.Name -like 'gunplay-*.jar' -or $_.Name -like 'fabric-api-*.jar' } | Remove-Item -Force
    foreach ($f in $latest.files) { Copy-Item -LiteralPath (Join-Path $temp $f.name) -Destination $mods }
    $options = Join-Path $Minecraft 'options.txt'            # your own keys, language and mouse settings, copied once
    if ((Test-Path -LiteralPath $options) -and -not (Test-Path -LiteralPath (Join-Path $GameDir 'options.txt'))) { Copy-Item -LiteralPath $options -Destination $GameDir }

    # the launcher's entry
    $now = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss.fff'Z'")
    $dir = $GameDir.Replace('\', '\\').Replace('"', '\"')
    $mine = '"' + $key + '" : { "name" : "Gunplay", "type" : "custom", "created" : "' + $now + '", "lastUsed" : "' + $now + '", "icon" : "TNT", "gameDir" : "' + $dir + '", "lastVersionId" : "' + $version + '" }'
    foreach ($file in $lists) {
        $text = Without ([IO.File]::ReadAllText($file))
        $open = [regex]'"profiles"\s*:\s*\{'
        if (-not $open.IsMatch($text)) { throw "$file has no list of profiles. Start the launcher once, close it, and run this again." }
        $at = $open.Match($text)
        $after = $at.Index + $at.Length
        $comma = if ($text.Substring($after).TrimStart().StartsWith('}')) { '' } else { ',' }
        $text = $text.Insert($after, "`n    " + $mine + $comma)
        Save $file $text
    }
    Write-Host ""
    Write-Host "Done. Open the Minecraft Launcher, pick ""Gunplay"" next to the Play button, and press Play."
    Write-Host "Game folder: $GameDir"
} finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
