# Builds dist\ShadowDefenderTool.exe from setup.py and prints its SHA-256.
# Needs Python 3.10+ (python.org or winget: winget install Python.Python.3.13 --scope user).
# The first run creates .venv with PyQt6, requests, urllib3 and PyInstaller; later runs reuse it.
param([string]$Python = '')
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

if (-not $Python) {
    $Python = @("$env:LOCALAPPDATA\Programs\Python\Python313\python.exe", (Get-Command python -ErrorAction SilentlyContinue).Source) |
        Where-Object { $_ -and (Test-Path $_) -and $_ -notmatch 'WindowsApps' } | Select-Object -First 1
}
if (-not $Python) { throw 'Python not found. Install it (winget install Python.Python.3.13 --scope user) or pass -Python <path>.' }

$venvPy = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
if (-not (Test-Path $venvPy)) {
    & $Python -m venv .venv
    if ($LASTEXITCODE -ne 0) { throw 'Creating .venv failed' }
    & $venvPy -m pip install --upgrade pip
    & $venvPy -m pip install PyQt6 requests urllib3 pyinstaller
    if ($LASTEXITCODE -ne 0) { throw 'Installing packages failed' }
}

& $venvPy -m PyInstaller --noconfirm --clean --onefile --windowed --icon icon.ico --name ShadowDefenderTool setup.py
if ($LASTEXITCODE -ne 0) { throw "PyInstaller failed with exit code $LASTEXITCODE" }

$exe = Join-Path $PSScriptRoot 'dist\ShadowDefenderTool.exe'
'{0}: {1:N1} MB' -f (Split-Path -Leaf $exe), ((Get-Item $exe).Length / 1MB)
'sha256: ' + (Get-FileHash -Algorithm SHA256 $exe).Hash.ToLower()
