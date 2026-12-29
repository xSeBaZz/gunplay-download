# Gunplay

A Minecraft mod about guns that feel good to shoot, and rounds of zombies to shoot them at. This is a test version for friends: **Gunplay 0.21.0** for **Minecraft: Java Edition 26.3** with Fabric.

You need your own Minecraft: Java Edition account. Everybody who plays together needs the same Gunplay version.

## Install with an AI (Windows, from nothing)

If you have an AI that can run commands on your computer (Claude Code, for example), paste this:

> Set up the Minecraft mod Gunplay on this computer, from nothing: Prism Launcher, a separate Gunplay instance and the mod. Follow https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/AI-INSTALL.md step by step. Read the script before you run it, leave my other Minecraft alone, never ask for my password, and tell me when I can log in and press Launch.

It installs [Prism Launcher](https://prismlauncher.org) if you do not have it and makes an instance called "Gunplay" with Minecraft 26.3, Fabric and the mod. Your ordinary Minecraft and other instances are left alone. A chat AI that cannot run commands can only talk you through the steps by hand below.

## Install by hand with Prism Launcher

1. Install Prism Launcher from <https://prismlauncher.org/download/windows> and open it. Answer yes to downloading Java automatically, and log in with the Microsoft account that owns Minecraft: Java Edition.
2. Press **Add Instance**, choose **Import**, paste this link and press OK:
   `https://github.com/xSeBaZz/gunplay-download/raw/main/files/Gunplay-Prism.zip`
3. Pick the new instance and press **Launch**. The first start downloads Minecraft and takes a few minutes.

## Install with one command (Windows)

Close the launcher and the game, open PowerShell and run one of these. Each script is short and says at its top what it does; read it first if you like.

With Prism Launcher ([`install-prism.ps1`](install-prism.ps1), installs Prism too if it is missing):

```powershell
iwr https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/install-prism.ps1 -OutFile "$env:TEMP\gunplay-prism.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\gunplay-prism.ps1"
```

With the official Minecraft Launcher ([`install.ps1`](install.ps1), `-Undo` at the end takes it out again):

```powershell
iwr https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/install.ps1 -OutFile "$env:TEMP\gunplay-install.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\gunplay-install.ps1"
```

## Update from an older version

Close the game and the launcher, then use the same prompt or the same command as before. The old Gunplay file is replaced, your settings and worlds are kept. If you imported the zip in Prism by hand: open the instance, **Edit**, **Mods**, remove the old Gunplay and add the [new file](files).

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

- [`files/gunplay-0.21.0.jar`](files/gunplay-0.21.0.jar): the mod. SHA-256 `0fd29cc268d46afcec18b1b3a124c98f7c3f57fdf9a9efb70c7e66e4ab5ca6d0`.
- Fabric API 0.165.0+26.3 by the FabricMC project (Apache License 2.0). The scripts fetch it from Fabric's own server; the zip holds an unchanged copy with its licence.
- Fabric Loader 0.20.1 comes from Fabric's own server as well.

## Map data

The map "Fengselet" is built from open map data: street and house outlines © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, available under the Open Database License (ODbL) 1.0; heights © [Kartverket](https://www.kartverket.no/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), simplified to blocks. The signs, shops and people in it are made up.

Not made by, or connected to, Mojang or Microsoft, or any place the maps resemble.
