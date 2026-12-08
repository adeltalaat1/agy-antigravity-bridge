"""Build a self-contained Windows launcher with the release allowlist."""
import base64
import io
from pathlib import Path
import runpy
import zipfile

root = Path(__file__).resolve().parent
manifest = runpy.run_path(str(root / "codex-antigravity-bridge/scripts/build_distribution.py"))
buf = io.BytesIO()
with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as bundle:
    bundle.write(root / "launch.ps1", "launch.ps1")
    for folder, names in (("agy", manifest["AGY_FILES"]), ("codex-antigravity-bridge", manifest["BRIDGE_FILES"])):
        for name in names:
            bundle.write(root / folder / name, folder + "/" + name)
header = r"""@echo off
setlocal
set "AGY_SELF=%~f0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop';$s=[IO.File]::ReadAllText($env:AGY_SELF);$b=$s.Substring($s.LastIndexOf(':AGY_DATA')+9).Trim();$d=Join-Path $env:TEMP ('agy-setup-'+[guid]::NewGuid());[void][IO.Directory]::CreateDirectory($d);try{$z=Join-Path $d 'bundle.zip';[IO.File]::WriteAllBytes($z,[Convert]::FromBase64String($b));Add-Type -AssemblyName System.IO.Compression.FileSystem;[IO.Compression.ZipFile]::ExtractToDirectory($z,$d); & (Join-Path $d 'launch.ps1')}finally{Remove-Item -LiteralPath $d -Recurse -Force}"
if errorlevel 1 pause
exit /b
:AGY_DATA
"""
(root.parent / "START-AGY.bat").write_bytes(header.replace("\n", "\r\n").encode("ascii") + base64.b64encode(buf.getvalue()) + b"\r\n")
