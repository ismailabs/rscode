# RSCode — Custom Orange VS Code Edition (Windows x64)

A custom Windows distribution of **[RSCode](https://github.com/rokartur/rscode)** ([rscode.app](https://rscode.app/)) — *Visual Studio Code, rebuilt in Rust* — packaged as a single Windows installer **`rscode.exe`** with the **original VS Code ribbon logo in orange** (`#C2410C` / `#EA580C` / `#FF8A4C`) applied across the entire experience:

- **Installer, Desktop, Start Menu & Taskbar Icon** (`RT_ICON` / `RT_GROUP_ICON`, `16×16` through `256×256`)
- **Titlebar App Icon** (embedded `512×512` PNG inside `rscode.exe`)
- **Empty-Editor Watermark / Letterpress** (embedded `rscode-letterpress` SVG inside `rscode.exe`)
- **Workbench Icon / Favicon SVG** (`resources/app/src/vs/workbench/browser/media/code-icon.svg`)

<p align="center">
  <img src="assets/vscode-orange-512.png" alt="Orange VS Code Logo" width="128" />
</p>

<p align="center">
  <img src="assets/preview-window.png" alt="RSCode Window with Orange VS Code Titlebar Icon and Watermark" width="760" />
</p>

---

## Download for Windows (x64)

> **Why Releases?** Both the installer (`rscode.exe`) and the bundled `bun.exe` runtime exceed GitHub's `100 MB` regular Git file limit, so the ready-to-install Windows executable is hosted directly under **GitHub Releases**.

1. Download **`rscode.exe`** directly from **[Latest Release](https://github.com/ismailabs/rscode/releases/latest/download/rscode.exe)** (or browse **[Releases](https://github.com/ismailabs/rscode/releases)**).
2. Double-click **`rscode.exe`** to install RSCode for your Windows user (`%LOCALAPPDATA%\Programs\RSCode` — no Administrator prompt required), create Desktop & Start Menu shortcuts, and add `rscode` to your `PATH`.

---

## Re-applying the Orange Logo to an Existing or Updated RSCode Install

If you update RSCode from upstream [rokartur/rscode](https://github.com/rokartur/rscode/releases), you can re-apply all four logo/favicon patches in place (requires Python 3 and `Pillow`):

```powershell
# Check current installation status without modifying files
python scripts/apply-orange-logo.py --check

# Apply all orange VS Code icon/favicon patches (close RSCode first)
python scripts/apply-orange-logo.py --target "$env:LOCALAPPDATA\Programs\RSCode"
```

---

## Repository Layout

| Path | Purpose |
| --- | --- |
| `assets/vscode-orange.ico` | Multi-resolution 32-bit RGBA `.ico` (`256`, `128`, `64`, `48`, `32`, `24`, `16`) |
| `assets/vscode-orange-512.png` | `512×512` RGBA PNG padded to `397,773` bytes for `rscode.exe` `.rdata` |
| `assets/letterpress-vscode.svg` | `680×680` VS Code silhouette padded to `504` bytes for the empty-editor watermark |
| `assets/vscode-orange.svg` | Tight `128×128` orange VS Code SVG for `code-icon.svg` |
| `scripts/apply-orange-logo.py` | Patches or audits all 4 icon/favicon targets on Windows |
| `scripts/rscode-installer.iss` | Inno Setup 6 script that builds the single-file `rscode.exe` Windows installer |
| `scripts/build-installer.ps1` | Verifies orange icon patches and compiles `dist/rscode.exe` |
| `upstream-source/` | Genuine unmodified upstream Rust workspace (`native/`) from `rokartur/rscode` (`v1.151.0.6`, commit `408c9e284dbfa3ce12127391db5fb3cbb55e3b5d`) |

---

## Upstream Source & Attribution

- **Genuine Rust Source:** Included verbatim in [`upstream-source/`](upstream-source/README.md) from **[rokartur/rscode](https://github.com/rokartur/rscode)** at tag **`v1.151.0.6`** (`408c9e284dbfa3ce12127391db5fb3cbb55e3b5d`), matching the distributed `rscode.exe` version.
- **Upstream Project:** [rokartur/rscode](https://github.com/rokartur/rscode) ([https://rscode.app/](https://rscode.app/)) by Artur Rok — licensed under the **Apache License 2.0** ([LICENSE.txt](LICENSE.txt)).
- **Derived From:** Visual Studio Code by Microsoft Corporation — MIT License ([NOTICE.txt](NOTICE.txt), [ThirdPartyNotices.txt](ThirdPartyNotices.txt)).
