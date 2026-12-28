# AGENTS.md — Guidance for AI Coding Agents

This repository packages a Windows x64 custom-branded build of **RSCode** (`rokartur/rscode`, [rscode.app](https://rscode.app/)) as a single-file Inno Setup installer (`rscode.exe`) using the **orange VS Code ribbon logo** (`#C2410C`, `#EA580C`, `#FF8A4C`).

---

## Architecture Notes

- **RSCode is a Rust + GPUI native binary**, not Electron (`vendor\gpui-fast\crates\gpui` is compiled into `rscode.exe`), bundled with `bun.exe` and `resources/app/`.
- **`upstream-source/` holds the unmodified upstream Rust workspace** (`native/` from `rokartur/rscode` tag `v1.151.0.6`, commit `408c9e284dbfa3ce12127391db5fb3cbb55e3b5d`). Keep `upstream-source/` untouched by branding/installer scripts and do not mark `upstream-source/crates/**` as vendored so GitHub Linguist accurately detects Rust.
- **Do not commit large binaries (`>100 MB`) to Git.** Both `rscode.exe` (`~120 MB`) and `bun.exe` (`~110 MB`) exceed GitHub's `100 MB` file limit. Full Windows installers (`dist/rscode.exe`) are distributed via **GitHub Releases**.
- Exclude machine-specific Inno Setup uninstaller files (`unins000.exe`, `unins000.dat`) and backup files (`*.bak`) when staging files into `scripts/rscode-installer.iss`.

---

## How the Logo / Favicon Patch Works

Updating only the `.exe` icon or `code-icon.svg` is **not sufficient** because GPUI embeds its titlebar PNG and empty-editor letterpress SVG directly inside `rscode.exe` `.rdata`. All **4 targets** must be updated:

1. **PE Executable Icon (`rscode.exe` `.rsrc`)**
   - Resource types: `RT_ICON` (`3`, IDs `1`–`7`) and `RT_GROUP_ICON` (`14`, ID `1`, locale `1033`).
   - Updated via Win32 `BeginUpdateResourceW` / `UpdateResourceW` / `EndUpdateResourceW` using `assets/vscode-orange.ico` (`256`, `128`, `64`, `48`, `32`, `24`, `16` 32-bit BGRA DIBs).
2. **Titlebar App Icon (`rscode.exe` `.rdata`, `397,773` bytes)**
   - Embedded via Rust `include_bytes!` (`512×512` PNG header `\x89PNG\r\n\x1a\n...\rIHDR` with width/height `512×512`).
   - Because Rust stores the slice length (`397,773`) in machine code/metadata, `assets/vscode-orange-512.png` includes a spec-valid PNG `tEXt` padding chunk before `IEND` so the total byte length equals **`397,773`** exactly.
3. **Empty-Editor Watermark (`rscode.exe` `.rdata`, `504` bytes)**
   - Located immediately after `rscode-letterpress-\xc0\x04.svg\x00`.
   - `assets/letterpress-vscode.svg` is space-padded before `</svg>\n` to match **`504`** bytes exactly up to the NUL terminator.
4. **Workbench SVG (`resources/app/src/vs/workbench/browser/media/code-icon.svg`)**
   - Replaced with `assets/vscode-orange.svg`.

---

## Common Agent Workflows

### Audit an Installation
```powershell
python scripts/apply-orange-logo.py --check --target "$env:LOCALAPPDATA\Programs\RSCode"
```

### Re-apply Logo Patch After Upstream Update
1. Ensure no `rscode.exe` process is running (`Get-Process -Name rscode -ErrorAction SilentlyContinue`).
2. Run:
   ```powershell
   python scripts/apply-orange-logo.py --target "$env:LOCALAPPDATA\Programs\RSCode"
   ```
3. Refresh Windows Explorer icon cache if needed (`ie4uinit.exe -ClearIconCache; ie4uinit.exe -show`).

### Build & Publish a New Windows Installer Release (`rscode.exe`)
Requires Inno Setup 6 (`winget install --id JRSoftware.InnoSetup -e`).
```powershell
powershell -ExecutionPolicy Bypass -File scripts/build-installer.ps1
gh release create "v<version>-orange" "dist\rscode.exe" --title "RSCode <version> (Orange VS Code Logo - Windows x64)"
```

> **Note for future upstream versions:** If upstream changes the embedded `512×512` PNG size (`397,773`) or letterpress SVG length (`504`), regenerate `assets/vscode-orange-512.png` and `assets/letterpress-vscode.svg` to match the new exact byte lengths detected in `.rdata` before patching.
