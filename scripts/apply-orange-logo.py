"""Apply or audit the orange VS Code logo/favicon across a Windows RSCode installation."""

import argparse
import ctypes
from ctypes import wintypes
import os
import shutil
import struct
import subprocess
import sys


REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS_DIR = os.path.join(REPO_ROOT, "assets")
DEFAULT_TARGET = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Programs", "RSCode")

LP_MARKER = b"rscode-letterpress-\xc0\x04.svg\x00"
ORIG_PNG_SIG = b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x02\x00\x00\x00\x02\x00"
EXPECTED_PNG_LEN = 397773
EXPECTED_SVG_LEN = 504


def find_embedded_offsets(data: bytes) -> tuple[int, int, int, int]:
    """Locate the letterpress SVG and 512x512 PNG slices inside rscode.exe."""
    lp_idx = data.find(LP_MARKER)
    if lp_idx == -1:
        raise RuntimeError("Could not locate rscode-letterpress marker in rscode.exe")
    svg_start = lp_idx + len(LP_MARKER)
    svg_end = data.find(b"\x00", svg_start)
    svg_len = svg_end - svg_start

    png_start = data.find(ORIG_PNG_SIG)
    if png_start == -1:
        raise RuntimeError("Could not locate 512x512 embedded PNG in rscode.exe")
    iend = data.find(b"IEND\xaeB`\x82", png_start)
    if iend == -1:
        raise RuntimeError("Could not locate IEND for embedded 512x512 PNG")
    png_len = (iend + 8) - png_start
    return svg_start, svg_len, png_start, png_len


def update_pe_icon(exe_path: str, ico_path: str) -> None:
    """Replace RT_ICON (1..7) and RT_GROUP_ICON (1, en-US) in a Windows PE executable."""
    with open(ico_path, "rb") as f:
        ico_data = f.read()

    _, typ, cnt = struct.unpack_from("<HHH", ico_data, 0)
    if typ != 1 or cnt == 0:
        raise ValueError(f"Invalid .ico file: {ico_path}")

    grp = bytearray(struct.pack("<HHH", 0, 1, cnt))
    dibs: list[tuple[int, bytes]] = []
    for i in range(cnt):
        w, h, cc, r, planes, bpp, sz, off = struct.unpack_from("<BBBBHHII", ico_data, 6 + i * 16)
        dibs.append((i + 1, ico_data[off : off + sz]))
        grp += struct.pack("<BBBBHHIH", w, h, cc, r, planes, bpp, sz, i + 1)

    kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    kernel32.BeginUpdateResourceW.argtypes = [wintypes.LPCWSTR, wintypes.BOOL]
    kernel32.BeginUpdateResourceW.restype = wintypes.HANDLE
    kernel32.UpdateResourceW.argtypes = [
        wintypes.HANDLE, ctypes.c_void_p, ctypes.c_void_p,
        wintypes.WORD, ctypes.c_void_p, wintypes.DWORD,
    ]
    kernel32.UpdateResourceW.restype = wintypes.BOOL
    kernel32.EndUpdateResourceW.argtypes = [wintypes.HANDLE, wintypes.BOOL]
    kernel32.EndUpdateResourceW.restype = wintypes.BOOL

    handle = kernel32.BeginUpdateResourceW(exe_path, False)
    if not handle:
        raise ctypes.WinError(ctypes.get_last_error())

    try:
        for idx, dib in dibs:
            buf = ctypes.create_string_buffer(dib, len(dib))
            if not kernel32.UpdateResourceW(handle, ctypes.c_void_p(3), ctypes.c_void_p(idx), 1033, buf, len(dib)):
                raise ctypes.WinError(ctypes.get_last_error())
        grp_buf = ctypes.create_string_buffer(bytes(grp), len(grp))
        if not kernel32.UpdateResourceW(handle, ctypes.c_void_p(14), ctypes.c_void_p(1), 1033, grp_buf, len(grp)):
            raise ctypes.WinError(ctypes.get_last_error())
        if not kernel32.EndUpdateResourceW(handle, False):
            raise ctypes.WinError(ctypes.get_last_error())
    except Exception:
        kernel32.EndUpdateResourceW(handle, True)
        raise


def check_target(target_dir: str) -> int:
    """Audit whether the target RSCode directory has all orange VS Code patches applied."""
    exe_path = os.path.join(target_dir, "rscode.exe")
    code_icon_path = os.path.join(target_dir, "resources", "app", "src", "vs", "workbench", "browser", "media", "code-icon.svg")

    with open(exe_path, "rb") as f:
        data = f.read()

    svg_start, svg_len, png_start, png_len = find_embedded_offsets(data)
    with open(os.path.join(ASSETS_DIR, "letterpress-vscode.svg"), "rb") as f:
        expected_lp = f.read()
    with open(os.path.join(ASSETS_DIR, "vscode-orange-512.png"), "rb") as f:
        expected_png = f.read()
    with open(os.path.join(ASSETS_DIR, "vscode-orange.svg"), "rb") as f:
        expected_code_icon = f.read()

    lp_ok = data[svg_start : svg_start + svg_len] == expected_lp
    png_ok = data[png_start : png_start + png_len] == expected_png
    old_lp_gone = data.count(b"skewX(-10)") == 0

    code_icon_ok = False
    if os.path.exists(code_icon_path):
        with open(code_icon_path, "rb") as f:
            code_icon_ok = f.read() == expected_code_icon

    print(f"Target: {target_dir}")
    print(f"  Embedded letterpress SVG patched : {lp_ok} (len={svg_len})")
    print(f"  Embedded 512x512 titlebar PNG    : {png_ok} (len={png_len})")
    print(f"  Old skewX(-10) mascot removed    : {old_lp_gone}")
    print(f"  Workbench code-icon.svg patched  : {code_icon_ok}")
    return 0 if (lp_ok and png_ok and old_lp_gone and code_icon_ok) else 1


def apply_target(target_dir: str, backup: bool) -> None:
    """Apply all 4 orange VS Code logo/favicon updates to the target RSCode directory."""
    exe_path = os.path.join(target_dir, "rscode.exe")
    code_icon_path = os.path.join(target_dir, "resources", "app", "src", "vs", "workbench", "browser", "media", "code-icon.svg")

    if not os.path.isfile(exe_path):
        raise FileNotFoundError(f"rscode.exe not found at: {exe_path}")

    if backup:
        if not os.path.exists(exe_path + ".bak"):
            shutil.copy2(exe_path, exe_path + ".bak")
        if os.path.exists(code_icon_path) and not os.path.exists(code_icon_path + ".bak"):
            shutil.copy2(code_icon_path, code_icon_path + ".bak")

    # 1. Update PE .rsrc icons first (before patching .rdata)
    update_pe_icon(exe_path, os.path.join(ASSETS_DIR, "vscode-orange.ico"))

    # 2. Patch embedded .rdata 512x512 PNG and letterpress SVG in-place
    with open(exe_path, "rb") as f:
        data = bytearray(f.read())

    svg_start, svg_len, png_start, png_len = find_embedded_offsets(data)
    if svg_len != EXPECTED_SVG_LEN:
        raise RuntimeError(f"Unexpected letterpress SVG length {svg_len} (expected {EXPECTED_SVG_LEN})")
    if png_len != EXPECTED_PNG_LEN:
        raise RuntimeError(f"Unexpected 512x512 PNG length {png_len} (expected {EXPECTED_PNG_LEN})")

    with open(os.path.join(ASSETS_DIR, "letterpress-vscode.svg"), "rb") as f:
        new_lp = f.read()
    with open(os.path.join(ASSETS_DIR, "vscode-orange-512.png"), "rb") as f:
        new_png = f.read()

    data[svg_start : svg_start + svg_len] = new_lp
    data[png_start : png_start + png_len] = new_png

    with open(exe_path, "wb") as f:
        f.write(data)

    # 3. Update workbench code-icon.svg
    os.makedirs(os.path.dirname(code_icon_path), exist_ok=True)
    shutil.copy2(os.path.join(ASSETS_DIR, "vscode-orange.svg"), code_icon_path)

    # 4. Refresh Windows shell icon cache
    ctypes.WinDLL("shell32").SHChangeNotify(0x08000000, 0x0000, None, None)
    subprocess.run(["ie4uinit.exe", "-show"], check=False)
    print("Successfully applied all orange VS Code logo/favicon updates.")


def main() -> int:
    parser = argparse.ArgumentParser(description="Apply or check orange VS Code logo patches for RSCode.")
    parser.add_argument("--target", default=DEFAULT_TARGET, help="Path to RSCode installation directory")
    parser.add_argument("--check", action="store_true", help="Verify patch status without modifying files")
    parser.add_argument("--no-backup", action="store_true", help="Skip creating .bak files")
    args = parser.parse_args()

    if args.check:
        return check_target(args.target)
    apply_target(args.target, backup=not args.no_backup)
    return check_target(args.target)


if __name__ == "__main__":
    sys.exit(main())
