# Installing Gunplay: instructions for an AI assistant

You are helping a person install the Minecraft mod **Gunplay** so they can join a friend's game. They may never have installed a mod. Keep what you tell them short and plain.

## What the result must be

- Minecraft: Java Edition **26.3** with **Fabric Loader 0.20.1** (0.19.0 or newer works), **Fabric API 0.165.0+26.3** and **gunplay-0.39.0.jar**, SHA-256 `5ead08cea6d1c3ed10db4716d2cc1d7afec061402e9890bcee3175cd62504a54`. The exact list, with the links and the SHA-256 of each file, is [`latest.json`](https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/latest.json); if it names a newer version than this page, `latest.json` is right.
- **In the launcher they already use.** The ordinary Minecraft Launcher is enough by itself. Never install Prism Launcher unless the person asks for it.
- Gunplay in **one** place: if it is on this PC already, that one is updated, wherever it is and whoever set it up. A new install goes in a game folder of its own, so the person's other worlds, mods and settings stay as they are.

## Quick way (Windows): one script for new installs and updates

1. If Minecraft or its launcher (`prismlauncher`, `MinecraftLauncher`) is running, ask the person to close it. Do not close it yourself.
2. Download <https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/gunplay.ps1> to a temporary folder and read it. It looks for Gunplay in the ordinary launcher's folders and in Prism Launcher and swaps only the Gunplay file where it finds it. If Gunplay is not here, it installs it for the launcher the person uses, with [`install.ps1`](install.ps1) (ordinary) or [`install-prism.ps1`](install-prism.ps1) (Prism) from this repository. It should do only what its first lines say.
   - If it stops and says that both launchers are used here, ask the person which one they play with and run it again with `-Launcher official` or `-Launcher prism`.
   - If Gunplay is somewhere it does not look (Modrinth app, CurseForge, a portable Prism: `-Data "<its folder>"`), ask the person before you install a second one, and swap the jar there by hand instead: delete the old `gunplay-*.jar`, put in the new one from `latest.json`, never two.
3. **Tell the person plainly what it leaves behind**, before you run it: a file "Oppdater Gunplay" on their desktop, a copy of the script in `%APPDATA%\Gunplay`, and, if they use Claude Code or Codex, one short text file (a skill) in that program's folder in their user folder, which tells it what "oppdater gunplay" means. If they do not want that, add `-NoWords`.
4. Run it:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File <path>\gunplay.ps1
   ```
5. Check that each `mods` folder it names holds exactly one `gunplay-*.jar` with the SHA-256 in `latest.json`. Tell the person how to start it (the line "Start it", or "Gunplay" next to the Play button after a new install) and how to join: Multiplayer, Direct Connection, paste the address the friend sent. Show them the path of the skill file if one was made, and say that from now on "oppdater gunplay" is enough, or a double-click on "Oppdater Gunplay" on the desktop. If you are another AI program that keeps such instructions somewhere else, you may offer to save the same two lines there (what the words mean, and the command that runs `%APPDATA%\Gunplay\gunplay.ps1`), but only when they say yes.

`gunplay.ps1 -Forget` takes those small files away again and leaves Gunplay installed.

## Which way, if the quick way does not fit

- The ordinary Minecraft Launcher: "Windows with the official Minecraft Launcher" below.
- Prism Launcher, only if the person uses it or asks for it: "Windows with Prism Launcher" below.
- On a Mac or Linux go to the end of this page.

## Rules

- Change nothing outside the steps below. Never delete or overwrite the person's worlds, mods, resource packs or launcher entries. If something of theirs is in the way, stop and ask.
- You need no administrator rights. The one question from Windows that may come is for Microsoft's Visual C++ runtime, which Prism's own installer fetches: the person answers it. Do not turn off antivirus or other protection, do not install other software, and do not use anything but the official download places named here.
- Never ask for, type or look for their Minecraft or Microsoft password, and do not open or read the launcher's account files. Logging in is theirs to do, in the launcher.
- They need their own Minecraft: Java Edition. If they do not have it, say so and stop.
- If a step fails, show them the message and stop. Do not improvise around a failed check of a file.

## Windows with the official Minecraft Launcher

1. **Look first.**
   - `%APPDATA%\.minecraft\launcher_profiles.json` or `launcher_profiles_microsoft_store.json` exists. If neither does, the launcher is not installed or was never started: ask them to install it from <https://www.minecraft.net/download>, start it once and log in. If they use another launcher, go to "Other launchers" below.
   - The launcher and the game are closed (no `MinecraftLauncher` or `Minecraft` process). If they are open, ask the person to close them. Do not kill them yourself.
   - Whether `%APPDATA%\.minecraft-gunplay` exists already. If it does, this is an update: the Gunplay and Fabric API files in its `mods` folder are replaced and everything else there is kept. Go on without asking.
2. **Get the script and read it.** Download <https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/install.ps1> to a temporary folder. Read all of it (about 110 lines). It should do only what its first lines say: read `latest.json`, fetch the files named there and one profile file from `meta.fabricmc.net`, check each SHA-256, write into `%APPDATA%\.minecraft-gunplay` and `%APPDATA%\.minecraft\versions`, and add one entry with the key `gunplay-mod` to the launcher's profile lists after copying each list to `<name>.before-gunplay`. If it does anything else, do not run it and tell the person.
3. **Run it.**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File <path>\install.ps1
   ```
   It ends with "Done." or with one message that says what is wrong.
4. **Check.**
   - `%APPDATA%\.minecraft-gunplay\mods` holds `gunplay-0.39.0.jar` and `fabric-api-0.165.0+26.3.jar`, and `Get-FileHash` gives the SHA-256 values in `latest.json`.
   - `%APPDATA%\.minecraft\versions\fabric-loader-0.20.1-26.3\fabric-loader-0.20.1-26.3.json` exists.
   - Each launcher profile list that exists is still valid JSON and has `profiles."gunplay-mod"` with `gameDir` set to the Gunplay folder.
5. **Tell the person:** open the Minecraft Launcher, pick "Gunplay" in the list next to the Play button, press Play. The first start downloads Minecraft 26.3 and takes a few minutes. To join their friend: Multiplayer, Direct Connection, paste the address the friend sent. Keys: left mouse shoots, right mouse aims, R reloads, E uses things, V is the knife.

## Windows with Prism Launcher

**Only if the person uses Prism Launcher or asked for it by name.** An older prompt pointed straight to this section: if Prism is not on this PC, or they play with the ordinary Minecraft Launcher, do not install Prism. Use the "Quick way" above instead.

1. **Look first.**
   - Is `prismlauncher` running? If so, ask the person to close it and the game. Do not kill it yourself.
   - Is Prism there already (`%LOCALAPPDATA%\Programs\PrismLauncher\prismlauncher.exe`, or a folder `%APPDATA%\PrismLauncher`)? Then the script leaves the program as it is and only adds one instance. If they use a portable Prism in a folder of its own, give the script that folder: `-Data "<folder>"`.
   - Is there an instance folder called `Gunplay` or `Gunplay-Prism` with a `gunplay-*.jar` in its mods already? Then this is an update, and the person has asked for it: the script swaps the Gunplay and Fabric API files there and keeps worlds, settings and other mods. Do not ask again, just go on.
2. **Get the script and read it.** Download <https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/install-prism.ps1> to a temporary folder and read all of it. It should do only what its first lines say: read `latest.json`, fetch the files named there, check each SHA-256, run Prism's official installer if Prism is missing, and write one instance folder called `Gunplay` (or update the one that is there). If it does anything else, do not run it and tell the person.
3. **Run it** (say first that Prism Launcher will be installed, if it is missing):
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File <path>\install-prism.ps1
   ```
   It takes a few minutes at most and ends with "Done." or with one message that says what is wrong.
4. **Check.** The last lines name the instance folder (usually `%APPDATA%\PrismLauncher\instances\Gunplay`). `mmc-pack.json` in it is valid JSON with `net.minecraft` 26.3, `net.fabricmc.fabric-loader` 0.20.1, `net.fabricmc.intermediary` and `org.lwjgl3`; `minecraft\mods` holds exactly one `gunplay-*.jar` and one `fabric-api-*.jar`, with the SHA-256 values in `latest.json`.
5. **Tell the person** what is left, in this order:
   1. Open Prism Launcher. The first time it asks a few things: language, yes to downloading Java automatically, the look, and to log in with the Microsoft account that owns Minecraft: Java Edition.
   2. Pick "Gunplay" and press Launch. The first start downloads Minecraft and Java and takes a few minutes.
   3. To join their friend: Multiplayer, Direct Connection, paste the address the friend sent. Keys: left mouse shoots, right mouse aims, R reloads, E uses things, V is the knife.

Taking it out again: right-click the instance "Gunplay" in Prism and delete it (its worlds go too). Prism itself is removed under Windows' installed apps.

## If it does not work

- The launcher shows no "Gunplay" entry: the launcher was open during the install and wrote over its list. Close it and run the script again.
- The launcher cannot start the version: have them start plain 26.3 once (an installation with version "release 26.3"), then Gunplay again.
- "Incompatible mods" at start: read the message. Only the two files above should be in the Gunplay `mods` folder unless the person put more there.
- They cannot join: everybody needs exactly the same Gunplay file as the host, and the host's address changes each time the host opens the world.

## Undo

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File <path>\install.ps1 -Undo
```

This takes the "Gunplay" entry out of the launcher. It leaves `%APPDATA%\.minecraft-gunplay` (worlds and settings made while playing Gunplay): delete that folder only if the person says so. The folder `%APPDATA%\.minecraft\versions\fabric-loader-0.20.1-26.3` may be deleted too, unless another launcher entry of theirs uses that version. The launcher lists as they were before the first install are beside them as `<name>.before-gunplay`.

## Other launchers, Mac, Linux

The scripts are only for Windows. Otherwise do the same by hand, with the files from `latest.json` (check their SHA-256):

- **Prism Launcher on a Mac or Linux:** install it from <https://prismlauncher.org/download>, then Add Instance, Import, and the link `https://github.com/xSeBaZz/gunplay-download/raw/main/files/Gunplay-Prism.zip`.
- **Modrinth app, CurseForge app:** have the person make a new instance (profile) with Minecraft 26.3 and the Fabric loader, in the app itself. Put the two jar files in that instance's `mods` folder. Do not put them in an instance they already play.
- **Official launcher on Mac or Linux:** the Minecraft folder is `~/Library/Application Support/minecraft` on a Mac and `~/.minecraft` on Linux. Do what the script does: save `https://meta.fabricmc.net/v2/versions/loader/26.3/0.20.1/profile/json` as `versions/fabric-loader-0.20.1-26.3/fabric-loader-0.20.1-26.3.json`, make a game folder beside the Minecraft folder (`minecraft-gunplay` or `.minecraft-gunplay`) with the two jars in `mods`, and, with the launcher closed and after a backup copy, add to `profiles` in `launcher_profiles.json`: `"gunplay-mod": {"name": "Gunplay", "type": "custom", "icon": "TNT", "gameDir": "<the game folder's full path>", "lastVersionId": "fabric-loader-0.20.1-26.3"}`. These two ways have not been tried on a real computer: say so to the person, and check the result as in step 4.
