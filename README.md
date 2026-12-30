# Gunplay

A Minecraft mod about guns that feel good to shoot, and rounds of zombies to shoot them at. This is a test version for friends: **Gunplay 0.39.0** for **Minecraft: Java Edition 26.3** with Fabric.

You need your own Minecraft: Java Edition account. Everybody who plays together needs the same Gunplay version.

## Update

Close the game and the launcher. Then either

- double-click **Oppdater Gunplay** on your desktop, or
- write **oppdater gunplay** to Claude Code (or Codex) on that PC.

Both are there once you have installed or updated one time in one of the ways below. Everybody who plays together has to update.

## Install or update with one line (Windows, no AI)

Open PowerShell, paste this and press Enter:

```powershell
irm https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/gunplay.ps1 | iex
```

[`gunplay.ps1`](gunplay.ps1) finds the Gunplay you have and updates it, or installs it with Prism Launcher. Your worlds and settings are kept and no other Minecraft is touched. It leaves a few small files so that the next update is easy, and says which: "Oppdater Gunplay" on the desktop, a copy of itself in `%APPDATA%\Gunplay`, and, only if you use Claude Code or Codex, a short text file (a skill) that tells it what "oppdater gunplay" means. `gunplay.ps1 -Forget` takes them away.

## Install or update with an AI (Windows)

If you have an AI that can run commands on your computer (Claude Code, for example), paste this:

> Install or update the Minecraft mod Gunplay on this PC: follow https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/AI-INSTALL.md. Find out yourself what is here already. You may leave behind the small files it names, so that "oppdater gunplay" is enough next time. Do not touch any other Minecraft, never ask for my password, and tell me when I can press Launch.

It installs [Prism Launcher](https://prismlauncher.org) if you do not have it and makes an instance called "Gunplay" with Minecraft 26.3, Fabric and the mod. Your ordinary Minecraft and other instances are left alone. A chat AI that cannot run commands can only talk you through the steps by hand below.

## Install by hand with Prism Launcher

1. Install Prism Launcher from <https://prismlauncher.org/download/windows> and open it. Answer yes to downloading Java automatically, and log in with the Microsoft account that owns Minecraft: Java Edition.
2. Press **Add Instance**, choose **Import**, paste this link and press OK:
   `https://github.com/xSeBaZz/gunplay-download/raw/main/files/Gunplay-Prism.zip`
3. Pick the new instance and press **Launch**. The first start downloads Minecraft and takes a few minutes.

## Install with one command, launcher of your choice (Windows)

Close the launcher and the game, open PowerShell and run one of these. Each script is short and says at its top what it does; read it first if you like.

With Prism Launcher ([`install-prism.ps1`](install-prism.ps1), installs Prism too if it is missing):

```powershell
iwr https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/install-prism.ps1 -OutFile "$env:TEMP\gunplay-prism.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\gunplay-prism.ps1"
```

With the official Minecraft Launcher ([`install.ps1`](install.ps1), `-Undo` at the end takes it out again):

```powershell
iwr https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/install.ps1 -OutFile "$env:TEMP\gunplay-install.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\gunplay-install.ps1"
```

## Install by hand with the official Minecraft Launcher

1. Close Minecraft and the launcher. Get the Fabric installer from <https://fabricmc.net/use/>, run it, set the Minecraft version to 26.3 and press Install.
2. Download [Gunplay-for-friends.zip](https://github.com/xSeBaZz/gunplay-download/raw/main/files/Gunplay-for-friends.zip) (always the newest version) and unpack it.
3. Press Windows + R, type `%appdata%\.minecraft` and press Enter. Copy both files from the zip's `mods` folder into the `mods` folder there (make it if it is missing, and move other mods out first). If an older `gunplay-….jar` is there, delete it: only one may be in the folder.
4. Open the launcher, pick the Fabric profile (its name has 26.3 in it) and press Play.

With another launcher (Modrinth app, CurseForge): make a Minecraft 26.3 instance with Fabric and put the two files in its `mods` folder. On Mac and Linux the steps are the same; the mods folder is inside your Minecraft folder.

## Playing

- Join a friend: Multiplayer, Direct Connection, paste the address your host sends you. On the same network the game shows up in the list by itself.
- Left mouse shoots, right mouse aims, R reloads, E uses things (doors, guns on walls, perk machines, boards), V is the knife, C or two quick presses of Shift slide.
- Stay near the host when the game is started, or you are not in it.
- Hosting: press "Zombies" on the title screen, pick a map and go in, then Esc and Open to LAN. The host starts the game at the board (the Wave Manager) when everybody is there. For play over the internet the host, and only the host, also needs [e4mc](https://modrinth.com/mod/e4mc) in the `mods` folder: it writes an address in the chat to send to friends.

## What is in the download

- [`files/gunplay-0.39.0.jar`](files/gunplay-0.39.0.jar): the mod. SHA-256 `5ead08cea6d1c3ed10db4716d2cc1d7afec061402e9890bcee3175cd62504a54`.
- Fabric API 0.165.0+26.3 by the FabricMC project (Apache License 2.0). The scripts fetch it from Fabric's own server; the zip holds an unchanged copy with its licence.
- Fabric Loader 0.20.1 comes from Fabric's own server as well.

## Map data

The map "Fengselet" is built from open map data: street and house outlines © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, available under the Open Database License (ODbL) 1.0; heights © [Kartverket](https://www.kartverket.no/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), simplified to blocks. The signs, shops and people in it are made up.

## Music and sounds

Music by Shane Ivers ([silvermansound.com](https://www.silvermansound.com)), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): "[The Witch Trial](https://www.silvermansound.com/free-music/the-witch-trial)" (cut and looped, parts of it louder), "[They Come At Night](https://www.silvermansound.com/free-music/they-come-at-night)", "[Against Time](https://www.silvermansound.com/free-music/against-time)", "[Endings](https://www.silvermansound.com/free-music/endings)", "[Fearful New World](https://www.silvermansound.com/free-music/fearful-new-world)", "[Chaise De l'Obscurité](https://www.silvermansound.com/free-music/chaise-de-lobscurite)", "[Hard Sell Hotel](https://www.silvermansound.com/free-music/hard-sell-hotel)" and "[The Gatekeepers](https://www.silvermansound.com/free-music/the-gatekeepers)" (whole, turned down, some with silence after them). The music may not be sold or passed on by itself.

The other recorded sounds are cut from CC0 recordings; lists of them are inside the jar.

Not made by, or connected to, Mojang or Microsoft, or any place the maps resemble.
