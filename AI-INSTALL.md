# Installing Gunplay: instructions for an AI assistant

You are helping a person install the Minecraft mod **Gunplay** so they can join a friend's game. They may never have installed a mod. Keep what you tell them short and plain.

## What the result must be

- Minecraft: Java Edition **26.3** with **Fabric Loader 0.20.1** (0.19.0 or newer works), **Fabric API 0.165.0+26.3** and **gunplay-0.21.0.jar**, SHA-256 `0fd29cc268d46afcec18b1b3a124c98f7c3f57fdf9a9efb70c7e66e4ab5ca6d0`. The exact list, with the links and the SHA-256 of each file, is [`latest.json`](https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/latest.json); if it names a newer version than this page, `latest.json` is right.
- In a **game folder of its own**, so the person's other worlds, mods and settings stay as they are.
- A "Gunplay" entry in their launcher that starts it.

## Rules

- Change nothing outside the steps below. Never delete or overwrite the person's worlds, mods, resource packs or launcher entries. If something of theirs is in the way, stop and ask.
- No administrator rights are needed. Do not turn off antivirus or other protection, do not install other software, and do not use anything but the official download places named here.
- Never ask for, type or look for their Minecraft or Microsoft password. Logging in to the launcher is theirs to do.
- They need their own Minecraft: Java Edition. If they do not have it, say so and stop.
- If a step fails, show them the message and stop. Do not improvise around a failed check of a file.

## Windows with the official Minecraft Launcher

1. **Look first.**
   - `%APPDATA%\.minecraft\launcher_profiles.json` or `launcher_profiles_microsoft_store.json` exists. If neither does, the launcher is not installed or was never started: ask them to install it from <https://www.minecraft.net/download>, start it once and log in. If they use another launcher, go to "Other launchers" below.
   - The launcher and the game are closed (no `MinecraftLauncher` or `Minecraft` process). If they are open, ask the person to close them. Do not kill them yourself.
   - Whether `%APPDATA%\.minecraft-gunplay` exists already. If it does, this is an update: tell the person that the Gunplay and Fabric API files in its `mods` folder will be replaced and everything else there is kept, and go on when they say yes.
2. **Get the script and read it.** Download <https://raw.githubusercontent.com/xSeBaZz/gunplay-download/main/install.ps1> to a temporary folder. Read all of it (about 110 lines). It should do only what its first lines say: read `latest.json`, fetch the files named there and one profile file from `meta.fabricmc.net`, check each SHA-256, write into `%APPDATA%\.minecraft-gunplay` and `%APPDATA%\.minecraft\versions`, and add one entry with the key `gunplay-mod` to the launcher's profile lists after copying each list to `<name>.before-gunplay`. If it does anything else, do not run it and tell the person.
3. **Run it.**
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File <path>\install.ps1
   ```
   It ends with "Done." or with one message that says what is wrong.
4. **Check.**
   - `%APPDATA%\.minecraft-gunplay\mods` holds `gunplay-0.21.0.jar` and `fabric-api-0.165.0+26.3.jar`, and `Get-FileHash` gives the SHA-256 values in `latest.json`.
   - `%APPDATA%\.minecraft\versions\fabric-loader-0.20.1-26.3\fabric-loader-0.20.1-26.3.json` exists.
   - Each launcher profile list that exists is still valid JSON and has `profiles."gunplay-mod"` with `gameDir` set to the Gunplay folder.
5. **Tell the person:** open the Minecraft Launcher, pick "Gunplay" in the list next to the Play button, press Play. The first start downloads Minecraft 26.3 and takes a few minutes. To join their friend: Multiplayer, Direct Connection, paste the address the friend sent. Keys: left mouse shoots, right mouse aims, R reloads, E uses things, V is the knife.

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

The script is only for Windows and the official launcher. Otherwise do the same by hand, with the files from `latest.json` (check their SHA-256):

- **Prism Launcher, Modrinth app, CurseForge app:** have the person make a new instance (profile) with Minecraft 26.3 and the Fabric loader, in the app itself. Put the two jar files in that instance's `mods` folder. Do not put them in an instance they already play.
- **Official launcher on Mac or Linux:** the Minecraft folder is `~/Library/Application Support/minecraft` on a Mac and `~/.minecraft` on Linux. Do what the script does: save `https://meta.fabricmc.net/v2/versions/loader/26.3/0.20.1/profile/json` as `versions/fabric-loader-0.20.1-26.3/fabric-loader-0.20.1-26.3.json`, make a game folder beside the Minecraft folder (`minecraft-gunplay` or `.minecraft-gunplay`) with the two jars in `mods`, and, with the launcher closed and after a backup copy, add to `profiles` in `launcher_profiles.json`: `"gunplay-mod": {"name": "Gunplay", "type": "custom", "icon": "TNT", "gameDir": "<the game folder's full path>", "lastVersionId": "fabric-loader-0.20.1-26.3"}`. These two ways have not been tried on a real computer: say so to the person, and check the result as in step 4.
