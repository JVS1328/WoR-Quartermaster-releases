# Publishes a new Quartermaster version for the WoR Mod Manager. See README.md.
#   .\release.ps1 1.0.1 -DryRun   check the dll, size, hash and game build without uploading
#   .\release.ps1 1.0.1           publish
param(
    [Parameter(Mandatory)][string]$Version,
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$Repo = 'JVS1328/WoR-Quartermaster-releases'
$Dll  = Join-Path $PSScriptRoot '..\WoR-Quartermaster\bin\Quartermaster.dll'
$changelog = Join-Path $PSScriptRoot 'changelog.txt'

if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw "Version must look like 1.0.1 (got '$Version')." }
$Tag = "v$Version"
if (-not (Test-Path $Dll)) { throw "Missing $Dll. Build it in ..\WoR-Quartermaster first (.\build.bat)." }

# Steam's manifest sits four folders up: Modding\<this repo> -> War of Rights -> common -> steamapps
$manifest = Join-Path $PSScriptRoot '..\..\..\..\appmanifest_424030.acf'
$build = [regex]::Match((Get-Content $manifest -Raw), '"buildid"\s+"(\d+)"').Groups[1].Value
if (-not $build) { throw "Couldn't read the game build id from $manifest." }

$name = Split-Path $Dll -Leaf  # the file the manager installs into bin\win_x64\mods
$size = (Get-Item $Dll).Length
$hash = (Get-FileHash $Dll -Algorithm SHA256).Hash.ToLower()
$notes = Get-Content $changelog -Raw -ErrorAction SilentlyContinue
if (-not $notes -or $notes -match 'WRITE WHAT CHANGED') { throw "Write this version's changes in changelog.txt first." }

Write-Host "Quartermaster $Tag  |  $name $([math]::Round($size/1KB)) KB  |  game build $build"
if ($DryRun) { Write-Host 'Dry run: nothing uploaded.'; return }

# No BOM: the manager reads the first line as "version <tag>" and Windows PowerShell's utf8 adds one.
$utf8 = New-Object System.Text.UTF8Encoding $false
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'manifest.txt'), "version $Tag`n$name $size $hash $Tag`n", $utf8)
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'gamebuild.txt'), "$build`n", $utf8)

$ErrorActionPreference = 'Continue' # native stderr would trip Stop in Windows PowerShell; check $LASTEXITCODE
gh release view $Tag --repo $Repo *> $null
if ($LASTEXITCODE -eq 0) { throw "$Tag already exists on $Repo. Pick a new version number." }

git add manifest.txt gamebuild.txt changelog.txt thumbnail.png description.txt
git commit -q -m "Release $Tag"
git push -q
if ($LASTEXITCODE -ne 0) { throw 'git push failed; nothing was released.' }

gh release create $Tag $Dll $changelog gamebuild.txt --repo $Repo --title "Quartermaster $Version" --notes-file $changelog
if ($LASTEXITCODE -ne 0) { throw "Upload failed. Delete the half-made $Tag release on GitHub and run this again." }
Write-Host "Published $Tag. Managers show it in Red's Corner on their next refresh."
