# Gunplay

A Minecraft mod about guns that feel good to shoot, and rounds of zombies to shoot them at. This is a test version for friends: **Gunplay 0.21.0** for **Minecraft: Java Edition 26.3** with Fabric.

You need your own Minecraft: Java Edition account. Everybody who plays together needs the same Gunplay version.

## Install with an AI (Windows)

If you have an AI that can work on your computer (Claude Code, for example), paste this:

> Install the Minecraft mod Gunplay on this computer. Follow the instructions at https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/AI-INSTALL.md step by step, read the install script before you run it, ask me before you replace anything of mine, and tell me when I can press Play.

It sets up a separate "Gunplay" entry in the Minecraft Launcher with a game folder of its own, so your other worlds and mods are left alone. A chat AI that cannot run commands can only talk you through the manual steps below.

## Install with one command (Windows, official Minecraft Launcher)

Close the Minecraft Launcher, open PowerShell and run:

```powershell
iwr https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/install.ps1 -OutFile "$env:TEMP\gunplay-install.ps1"; powershell -NoProfile -ExecutionPolicy Bypass -File "$env:TEMP\gunplay-install.ps1"
```

[`install.ps1`](install.ps1) is short and says at its top what it does. Read it first if you like. To take Gunplay out again, run the second half with `-Undo` at the end.

## Update from an older version

Close the game and the launcher, then use the same prompt or the same command again. The old Gunplay file is replaced, your settings and worlds are kept.

## Install by hand

1. Close Minecraft and the launcher. Get the Fabric installer from <https://fabricmc.net/use/>, run it, set the Minecraft version to 26.3 and press Install.
2. Download [Gunplay-for-friends.zip](https://github.com/xSeBaZz/gunplay-download/raw/main/files/Gunplay-for-friends.zip) (always the newest version) and unpack it.
3. Press Windows + R, type `%appdata%\.minecraft` and press Enter. Copy both files from the zip's `mods` folder into the `mods` folder there (make it if it is missing, and move other mods out first). If an older `gunplay-….jar` is there, delete it: only one may be in the folder.
4. Open the launcher, pick the Fabric profile (its name has 26.3 in it) and press Play.

With another launcher (Prism, Modrinth app, CurseForge): make a Minecraft 26.3 instance with Fabric and put the two files in its `mods` folder. On Mac and Linux the steps are the same; the mods folder is inside your Minecraft folder.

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
