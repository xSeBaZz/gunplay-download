# Gunplay installer for Windows with Prism Launcher, from nothing at all.
#
# What it does, and nothing else:
#   1. Reads latest.json from this repository (which files, which versions, their SHA-256).
#   2. If Prism Launcher is not there: fetches its official installer from Prism's own releases
#      on GitHub, checks its SHA-256 and runs it. It installs for this user only. It also fetches
#      Microsoft's Visual C++ runtime, for which Windows may ask for a yes.
#   3. Makes ONE instance called "Gunplay" in Prism: Minecraft 26.3, Fabric, and in its own mods
#      folder Gunplay and Fabric API, after checking each file's SHA-256.
# Other instances, the ordinary Minecraft (.minecraft) and accounts are not touched.
# Prism itself downloads Minecraft and Java the first time you press Launch.
# Run it again to update: only the Gunplay and Fabric API files and the version numbers change.
# To take it out again: right-click the instance in Prism and delete it.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File install-prism.ps1
param(
    [string]$Data = $(if ($env:PRISMLAUNCHER_DATA_DIR) { $env:PRISMLAUNCHER_DATA_DIR } else { Join-Path $env:APPDATA 'PrismLauncher' }),
    [switch]$UpdateOnly,                                # do nothing if this Prism has no Gunplay yet
    [string]$Program,                                   # prismlauncher.exe, if it is somewhere unusual
    [string]$Source = "https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main"
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Fetch($url, $to) {
    if (Test-Path -LiteralPath $url) { Copy-Item -LiteralPath $url -Destination $to -Force }
    else { Invoke-WebRequest -Uri $url -OutFile $to -UseBasicParsing }
}
function FetchChecked($url, $to, $sha256) {
    Fetch $url $to
    $hash = (Get-FileHash -LiteralPath $to -Algorithm SHA256).Hash
    if ($hash -ne $sha256) { throw "$(Split-Path $to -Leaf) is not the file it should be (SHA-256 $hash). Stopped." }
    Write-Host "  checked $(Split-Path $to -Leaf)"
}
function FindPrism {
    $places = @($Program)
    $key = Get-ItemProperty -Path 'HKCU:\Software\PrismLauncher' -ErrorAction SilentlyContinue
    if ($key -and $key.InstallDir) { $places += Join-Path $key.InstallDir 'prismlauncher.exe' }
    if ($env:LOCALAPPDATA) { $places += Join-Path $env:LOCALAPPDATA 'Programs\PrismLauncher\prismlauncher.exe' }
    $command = Get-Command 'prismlauncher' -ErrorAction SilentlyContinue
    if ($command) { $places += $command.Source }
    return $places | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
}

if (Get-Process -Name 'prismlauncher' -ErrorAction SilentlyContinue) {
    throw "Prism Launcher is open. Close it and the game, then run this again."
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ("gunplay-" + [Guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $temp
try {
    $list = Join-Path $temp 'latest.json'
    Fetch "$Source/latest.json" $list
    $latest = [IO.File]::ReadAllText($list) | ConvertFrom-Json
    Write-Host "Gunplay $($latest.version) for Minecraft $($latest.minecraft), Fabric Loader $($latest.loader)"
    foreach ($f in $latest.files) { FetchChecked $f.url (Join-Path $temp $f.name) $f.sha256 }

    # Prism itself
    $prism = FindPrism
    $config = Join-Path $Data 'prismlauncher.cfg'
    if ($UpdateOnly -and -not (Test-Path -LiteralPath $config)) { return }
    if ($prism) { Write-Host "  Prism Launcher is here already: $prism" }
    elseif (Test-Path -LiteralPath $config) { Write-Host "  Prism Launcher has been used here already ($Data)" }
    else {
        $setup = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { $latest.prism.arm64 } else { $latest.prism.x64 }
        $exe = Join-Path $temp 'PrismLauncher-Setup.exe'
        FetchChecked $setup.url $exe $setup.sha256
        Write-Host "  installing Prism Launcher $($latest.prism.version) (say yes if Windows asks about Visual C++)"
        $run = Start-Process -FilePath $exe -ArgumentList '/S' -Wait -PassThru
        $prism = FindPrism
        if (-not $prism) { throw "Prism Launcher did not install (code $($run.ExitCode)). Install it from https://prismlauncher.org/download/windows and run this again." }
    }

    # where this Prism keeps its instances
    $instances = 'instances'
    if (Test-Path -LiteralPath $config) {
        $line = [IO.File]::ReadAllLines($config) | Where-Object { $_ -match '^InstanceDir=(.+)$' } | Select-Object -First 1
        if ($line) { $instances = $line.Substring(12).Trim().Trim('"').Replace('\\', '\') }
    }
    if (-not [IO.Path]::IsPathRooted($instances)) { $instances = Join-Path $Data $instances }

    # the instance
    $home1 = Join-Path $instances 'Gunplay'
    $adopted = $false                                   # made by hand or imported from the zip: only its files are swapped
    if (-not (Test-Path -LiteralPath (Join-Path $home1 'gunplay-installer.txt'))) {
        foreach ($name in 'Gunplay', 'Gunplay-Prism') {
            foreach ($inner in 'minecraft', '.minecraft') {
                $there = Join-Path (Join-Path (Join-Path $instances $name) $inner) 'mods'
                if (-not $adopted -and (Test-Path -LiteralPath $there) -and (Get-ChildItem -LiteralPath $there -Filter 'gunplay-*.jar')) {
                    $home1 = Join-Path $instances $name
                    $adopted = $true
                }
            }
        }
        if (-not $adopted -and $UpdateOnly) { return }
        if (-not $adopted -and (Test-Path -LiteralPath $home1)) {
            throw "There is already an instance folder $home1 without Gunplay in it, which this script did not make. Rename or remove it in Prism, then run this again."
        }
    }
    $mark = Join-Path $home1 'gunplay-installer.txt'
    $game = Join-Path $home1 'minecraft'
    if (Test-Path -LiteralPath (Join-Path $home1 '.minecraft')) { $game = Join-Path $home1 '.minecraft' }
    $mods = Join-Path $game 'mods'
    $null = New-Item -ItemType Directory -Force -Path $mods
    if (-not $adopted) { [IO.File]::WriteAllText($mark, "Made by install-prism.ps1 from github.com/xSeBaZz/gunplay-download`n", $utf8) }
    Get-ChildItem -LiteralPath $mods -File | Where-Object { $_.Name -like 'gunplay-*.jar*' -or $_.Name -like 'fabric-api-*.jar*' } | Remove-Item -Force
    foreach ($f in $latest.files) { Copy-Item -LiteralPath (Join-Path $temp $f.name) -Destination $mods }

    # (all four parts by name: Prism does not start an instance that leaves out what the others need)
    $parts = foreach ($c in $latest.prism.components) {
        '{ "uid": "' + $c.uid + '", "version": "' + $c.version + '"' + $(if ($c.important) { ', "important": true' }) + $(if ($c.dependencyOnly) { ', "dependencyOnly": true' }) + ' }'
    }
    $pack = '{ "formatVersion": 1, "components": [ ' + ($parts -join ', ') + ' ] }'
    $packFile = Join-Path $home1 'mmc-pack.json'
    if (-not $adopted -or -not (Test-Path -LiteralPath $packFile) -or -not [IO.File]::ReadAllText($packFile).Contains('"' + $latest.minecraft + '"')) {
        [IO.File]::WriteAllText($packFile, $pack, $utf8)
    }
    $settings = Join-Path $home1 'instance.cfg'
    if (-not (Test-Path -LiteralPath $settings)) {
        [IO.File]::WriteAllText($settings, "[General]`nConfigVersion=1.2`nInstanceType=OneSix`niconKey=default`nname=Gunplay`n", $utf8)
    }
    Write-Host ""
    Write-Host "Done: Gunplay $($latest.version). Open Prism Launcher, log in with the Microsoft account that owns Minecraft: Java Edition,"
    Write-Host "pick ""Gunplay"" and press Launch. The first start downloads Minecraft and Java."
    if ($prism) { Write-Host "Prism: $prism" }
    Write-Host "Instance: $home1"
} finally {
    Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
