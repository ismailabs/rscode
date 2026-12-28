# RSCode — Custom Orange VS Code Edition (Windows x64)

A custom Windows distribution of **[RSCode](https://github.com/rokartur/rscode)** ([rscode.app](https://rscode.app/)) — *Visual Studio Code, rebuilt in Rust* — repackaged with the **original VS Code ribbon logo in orange** (`#C2410C` / `#EA580C` / `#FF8A4C`) across the entire Windows experience:

- **Windows Executable & Taskbar Icon** (`RT_ICON` / `RT_GROUP_ICON` in `rscode.exe`, `16×16` through `256×256`)
- **Desktop & Start Menu Shortcut Icons**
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

> **Why Releases instead of cloning?** `rscode.exe` (`119.9 MB`) and `bun.exe` (`110.0 MB`) exceed GitHub's `100 MB` regular Git file limit, and downloading via GitHub's *"Download ZIP"* button would not include large LFS binaries. Ready-to-run Windows builds are published under **GitHub Releases**.

1. Go to **[Releases](https://github.com/ismailabs/rscode/releases)** and download **`RSCode-1.151.0.6-orange-win32-x64.zip`**.
2. Extract the archive anywhere on your Windows PC (for example `C:\Users\<You>\AppData\Local\Programs\RSCode` or `C:\Tools\RSCode`).
3. Run **`rscode.exe`**.
4. *(Optional)* Create Desktop and Start Menu shortcuts from the extracted folder:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\create-shortcuts.ps1
   ```

---

## Re-applying the Orange Logo to an Existing or Updated RSCode Install

If you install an upstream update from [rokartur/rscode](https://github.com/rokartur/rscode/releases), you can re-apply all four logo/favicon patches in place (requires Python 3 and `Pillow`):

```powershell
# Check current installation status without modifying files
python scripts/apply-orange-logo.py --check

# Apply all orange VS Code icon/favicon patches (make sure RSCode is closed first)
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
| `scripts/build-portable-zip.ps1` | Builds a clean portable `.zip` for GitHub Releases (`unins000.*` excluded) |
| `scripts/create-shortcuts.ps1` | Helper script to create Desktop & Start Menu shortcuts |

---

## Upstream Credit & License

- **Upstream Project:** [rokartur/rscode](https://github.com/rokartur/rscode) ([https://rscode.app/](https://rscode.app/)) by Artur Rok — licensed under the **Apache License 2.0** ([LICENSE.txt](LICENSE.txt)).
- **Derived From:** Visual Studio Code by Microsoft Corporation — MIT License ([NOTICE.txt](NOTICE.txt), [ThirdPartyNotices.txt](ThirdPartyNotices.txt)).
