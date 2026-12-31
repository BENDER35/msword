# Mirror Status
- GitHub: https://github.com/BENDER35/msword
- GitLab: https://gitlab.com/BENDER_5000/msword

This project is mirrored between GitHub and GitLab for backup and accessibility.


This project is a fully working native Windows x64 port of Microsoft Word for
Windows 1.1a, whose historical codename was **Opus**. It builds the original
Word source and resources together with modern replacements for the 16-bit
assembly, segmented-memory, and Win16 platform boundaries.

The result is the original Word application and user experience running as a
64-bit Windows executable. This is not an emulator or a reimplementation using
a modern editor control.

## Requirements

### Windows (native build)

- 64-bit Windows
- Visual Studio 2022 with **Desktop development with C++**
- A Windows 10 or Windows 11 SDK installed through Visual Studio
- CMake 3.25 or newer
- Python 3 (for the `GenerateElxStid.py` build helper)

### Linux (cross-compilation with MinGW-w64)

- CMake 3.25 or newer
- Ninja
- Python 3
- MinGW-w64 (`sudo apt install mingw-w64`)
- Wine (optional, to run the resulting `.exe`)

## Build and run

### Windows

Clone the repository, configure the included CMake preset, and build it from a
PowerShell prompt:

```powershell
git clone https://github.com/jmarshall23/msword.git
Set-Location msword\src

cmake --preset x64-debug
cmake --build --preset x64-debug

& ..\bin\WORD1.exe
```

For an optimized build, use the release preset instead:

```powershell
cmake --preset x64-release
cmake --build --preset x64-release
& ..\bin\WORD1.exe
```

The presets use the Visual Studio 2022 x64 generator. After configuration, the
generated solution can also be opened directly from
`out\MicrosoftWordX64Port.sln`; use `WORD1` as the startup project.

### Linux (cross-compile → run with Wine)

Use the included setup script for a one-shot install + configure:

```bash
git clone https://github.com/jmarshall23/msword.git
cd msword/src
chmod +x setup-linux.sh
./setup-linux.sh
```

The script installs `mingw-w64`, `ninja-build`, and `python3` if needed,
then runs the initial CMake configure step.  After that, build and run with:

```bash
cmake --build --preset linux-x64-debug
wine ../bin/WORD1.exe
```

For a release build:

```bash
cmake --preset linux-x64-release
cmake --build --preset linux-x64-release
wine ../bin/WORD1.exe
```

> **Note:** The resulting binary is a native Windows x64 `.exe`.
> Wine is only needed on Linux to run it; on Windows it runs directly.



## Test

Run the complete Debug test suite from the repository root:

```powershell
ctest --test-dir .\out -C Debug --output-on-failure
```

Or, when your current directory is `src`:

```powershell
ctest --test-dir ..\out -C Debug --output-on-failure
```

For a release build, replace `Debug` with `Release`. The suite covers the
ported x64 runtime, original Word data structures and command tables, process
startup, and automated UI workflows including typing, selection, formatting,
dialogs, and saving.

On Linux (cross-compiled build; tests run through Wine):

```bash
cd src
cmake --build --preset linux-x64-debug
ctest --test-dir ../out-linux --output-on-failure
```

## Project layout

| Path | Purpose |
| --- | --- |
| `src/Opus/` | Original Microsoft Word/Opus application source and resources |
| `src/OpusEtAl/` | Original supporting tools, libraries, and build inputs |
| `src/OpusProg/` | Historical program documentation |
| `src/port/original/` | x64 compatibility layer, translated routines, and tests |
| `src/port/tools/` | Native replacements for historical build-time tools |
| `src/cmake/` | Resource and source-generation helpers |
| `out/` | CMake cache and generated Visual Studio solution |
| `out-linux/` | CMake cache for the Linux/MinGW-w64 cross-compile |
| `build/` | Intermediate tools, tests, probes, PDBs, and diagnostics |
| `bin/` | Final executable and runtime files |

`out`, `build`, and `bin` are generated locally during configuration and
compilation.

## How the port works

The original C and resource files remain the authoritative implementation.
The port adds only the platform work needed to build and run that code safely
on 64-bit Windows:

- 16-bit x86 assembly entry points are translated to fixed-width C or C++.
- Segmented and double-indirect memory handles are mapped to an x64-safe native
  runtime.
- Win16-specific startup, messaging, graphics, file, and resource behavior is
  adapted to current Win32 APIs.
- Original command, dialog, cursor, bitmap, and other generated assets are
  rebuilt by native host tools as part of the CMake graph.
- Unit, runtime, smoke, and UI tests guard compatibility with the original
  algorithms and application behavior.

CMake inventories the legacy assembly tree but does not compile those modules
into native targets. This keeps the historical implementation available as a
reference while ensuring all shipped code is valid for AMD64.

## Useful targets

| Target | Description |
| --- | --- |
| `WORD1` | The native x64 Microsoft Word executable |
| `opus_original_engine` | Original Word application engine compiled for x64 |
| `opus_x64_runtime` | Native runtime and translated assembly behavior |
| `opus_word1_ui_test` | Automated end-to-end UI test driver |
| `legacy_sources` | IDE-visible reference collection of the original assembly |

Build a specific target with:

```powershell
cmake --build --preset x64-debug --target WORD1
```

## Contributing

Changes should preserve the original Word behavior while keeping all native
interfaces pointer-width safe. Prefer source-equivalent translations of
historical routines, isolate unavoidable Windows API adaptation at the port
boundary, and add focused tests for newly translated behavior.

## Copyright

The historical source files retain their original Microsoft and third-party
copyright notices. This repository does not currently include a top-level
license file; review the applicable rights before redistributing the source or
binaries.


## Uso en Windows

- **WSL2 (recomendado):** `wsl --install`, después abre Ubuntu y ejecuta los scripts `.sh` como en Linux.
- **PowerShell nativo:** los scripts de espejo tienen versión `.ps1` en `scripts/`:

```powershell
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\scripts\mirror-to-gitlab.ps1
$env:GH_TOKEN = "tu-token-de-github"
.\scripts\mirror-to-github.ps1
```

- Si el script principal solo existe en Bash, ejecútalo desde WSL o Git Bash.


## Uso en Android

- **Termux (recomendado):** instala Termux desde F-Droid y ejecuta `pkg update && pkg install git openssh`; después clona el repositorio con `git clone <url>`.
- **Scripts de espejo para Termux:** están en `scripts/` con el sufijo `.termux.sh`:

```bash
export GITLAB_TOKEN="tu-token-de-gitlab"
./scripts/mirror-to-gitlab.termux.sh
export GH_TOKEN="tu-token-de-github"
./scripts/mirror-to-github.termux.sh
```

- Los scripts `.sh` originales también funcionan en Termux. Si alguna herramienta requiere escritorio, usa `proot-distro install ubuntu`.


## Versión Windows (.NET)

El espejo también está implementado en C#/.NET 10 en `dotnet/MirrorNet`:

```powershell
cd dotnet\MirrorNet
dotnet publish -c Release -r win-x64 --self-contained false
$env:GITLAB_TOKEN = "tu-token-de-gitlab"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=gitlab
$env:GH_TOKEN = "tu-token-de-github"
.\bin\Release\net10.0\win-x64\publish\MirrorNet.exe --to=github
```

Los repositorios de destino ya vienen configurados en `mirror.json`; también puedes indicarlos con `--repo=owner/name.git`.

<!-- PLATAFORMAS:INICIO -->
## Plataformas: Windows · Android (APK) · Termux y espejo GitHub <-> GitLab

| Plataforma | Versión en este repo | Uso |
|---|---|---|
| Linux | Programa principal del repo (`ver README`) | Ejecuta el programa como indica el README principal |
| Windows | `windows/msword.cmd` / `windows/msword.ps1` | `powershell -ExecutionPolicy Bypass -File windows\msword.ps1 --list` · `windows\msword.cmd` |
| Android (APK) | `android/msword.apk` (WebView + puente a Termux) | Instala el APK y pulsa «Ejecutar en Termux» (requiere Termux de F-Droid) |
| Termux | `termux/msword.sh` | `bash termux/msword.sh --install` · `bash termux/msword.sh --list` · `bash termux/msword.sh --run 1` |

- **Espejo bidireccional automático:** GitHub: https://github.com/BENDER35/msword · GitLab: https://gitlab.com/BENDER_5000/msword
- GitLab → GitHub: *push mirror* nativo de GitLab (Settings → Repository → Mirroring) + respaldo `mirror-pull-gitlab.yml`.
- GitHub → GitLab: workflow `mirror-to-gitlab.yml` + `scripts/mirror.sh --to gitlab` (sin `--force`; si diverge, avisa).
- Verificar sin escribir: `bash scripts/mirror.sh --to gitlab --verify` y `bash scripts/mirror.sh --to github --verify`.
- Detalle completo y comandos de compilación: [`PLATAFORMAS.md`](PLATAFORMAS.md).
<!-- PLATAFORMAS:FIN -->
