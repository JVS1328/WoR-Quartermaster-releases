# WoR-Quartermaster-releases

Public release files for **Quartermaster**, a War of Rights mod that picks your preferred rifle and revolver whenever
you join a regiment or change class. Read by the [WoR Mod Manager](https://github.com/JVS1328/WoR-ModManager-releases).
The mod's source lives in a private repo; this repo only holds what players download.

Quartermaster is a DLL (`Quartermaster.dll`) that installs into `War of Rights\bin\win_x64\mods`, loaded by the WoR Mod
Loader (`winmm.dll`, which the Mod Manager installs). It only makes the weapon pick a click on the deployment screen would.

## What the manager reads

| File | Where | What it's for |
|---|---|---|
| `thumbnail.png` | this repo | Picture on the mod's card (16:9). |
| `description.txt` | this repo | Card text. |
| `manifest.txt` | this repo | The current version: `Quartermaster.dll` with its checksum and the release that holds it. Written by `release.ps1`. |
| Releases | Releases tab | Tag = version (`v1.0.0`). Each holds `Quartermaster.dll` + `changelog.txt` + `gamebuild.txt`. |

## Releasing a new version

1. Build `Quartermaster.dll` in the source repo (`.\build.bat`).
2. Write this version's notes in `changelog.txt`.
3. `.\release.ps1 1.0.1 -DryRun` to check, then `.\release.ps1 1.0.1` to publish.

`gamebuild.txt` records the Steam build the mod was last checked against; the manager warns players whose game is a
different build. The mod finds the game code it hooks by pattern at startup, so it usually keeps working after an
update; on a build where a pattern no longer matches it does nothing until updated.
