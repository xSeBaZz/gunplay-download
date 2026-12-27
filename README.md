# Gunplay

A Minecraft mod about guns that feel good to shoot, and rounds of zombies to shoot them at. This is a test version for friends: **Gunplay 0.13.0** for **Minecraft: Java Edition 26.3** with Fabric.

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

## Install by hand

1. Close Minecraft and the launcher. Get the Fabric installer from <https://fabricmc.net/use/>, run it, set the Minecraft version to 26.3 and press Install.
2. Download [Gunplay-for-friends.zip](https://github.com/xSeBaZz/gunplay-download/raw/main/files/Gunplay-for-friends.zip) (always the newest version) and unpack it.
3. Press Windows + R, type `%appdata%\.minecraft` and press Enter. Copy both files from the zip's `mods` folder into the `mods` folder there (make it if it is missing, and move other mods out first).
4. Open the launcher, pick the Fabric profile (its name has 26.3 in it) and press Play.

With another launcher (Prism, Modrinth app, CurseForge): make a Minecraft 26.3 instance with Fabric and put the two files in its `mods` folder. On Mac and Linux the steps are the same; the mods folder is inside your Minecraft folder.

## Playing

- Join a friend: Multiplayer, Direct Connection, paste the address your host sends you. On the same network the game shows up in the list by itself.
- Left mouse shoots, right mouse aims, R reloads, E uses things (doors, guns on walls, perk machines, boards), V is the knife, C or two quick presses of Shift slide.
- Stay near the host when the game is started, or you are not in it.

## What is in the download

- [`files/gunplay-0.13.0.jar`](files/gunplay-0.13.0.jar): the mod. SHA-256 `26610e9ef524ab5766788d5b9e90857d343f9f7d53d6545f5264d0dfe1ef0d4f`.
- Fabric API 0.165.0+26.3 by the FabricMC project (Apache License 2.0). The scripts fetch it from Fabric's own server; the zip holds an unchanged copy with its licence.
- Fabric Loader 0.20.1 comes from Fabric's own server as well.

Not made by, or connected to, Mojang or Microsoft.
