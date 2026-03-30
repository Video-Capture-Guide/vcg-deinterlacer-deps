# --- install.ps1 ---
@'
# VCG-Deinterlacer Dependency Installer
param([switch]$Silent)
$ErrorActionPreference = "Stop"
function Write-Status($msg) { if (-not $Silent) { Write-Host $msg } }
function Write-Err($msg)    { Write-Host "ERROR: $msg" -ForegroundColor Red }

function Find-Python {
    foreach ($p in @("${env:ProgramFiles}\VapourSynth\python.exe","${env:ProgramFiles(x86)}\VapourSynth\python.exe")) {
        if (Test-Path $p) { return $p }
    }
    $sys = Get-Command python -ErrorAction SilentlyContinue
    if ($sys) { return $sys.Source }
    $u = Get-Item "${env:LOCALAPPDATA}\Programs\Python\Python3*\python.exe" -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($u) { return $u.FullName }
    return $null
}
function Find-VSRepo {
    foreach ($r in @("${env:ProgramFiles}\VapourSynth","${env:ProgramFiles(x86)}\VapourSynth","${env:APPDATA}\VapourSynth")) {
        $c = Join-Path $r "vsrepo.py"; if (Test-Path $c) { return $c }
    }
    return $null
}

Write-Status ""; Write-Status "VCG-Deinterlacer - Dependency Installer"; Write-Status "========================================"
$python = Find-Python
if (-not $python) { Write-Err "Python not found. Please install VapourSynth first."; exit 1 }
Write-Status "Python  : $python"
$vsrepo = Find-VSRepo
if (-not $vsrepo) { Write-Err "vsrepo.py not found. Please reinstall VapourSynth from vapoursynth.com"; exit 1 }
Write-Status "vsrepo  : $vsrepo"; Write-Status ""

Write-Status "Updating plugin index..."
& $python $vsrepo update
if ($LASTEXITCODE -ne 0) { Write-Err "vsrepo update failed (network issue?). Continuing with cached index..." }

Write-Status ""; Write-Status "Installing lsmas (L-SMASH Works)..."
& $python $vsrepo install lsmas
if ($LASTEXITCODE -ne 0) { Write-Err "lsmas install failed."; exit 1 }

Write-Status ""; Write-Status "Installing ffms2 (FFmpegSource2)..."
& $python $vsrepo install ffms2
if ($LASTEXITCODE -ne 0) { Write-Err "ffms2 install failed."; exit 1 }

Write-Status ""; Write-Status "All plugins installed successfully."
Write-Status "You can now convert MiniDV files in VCG-Deinterlacer."
'@ | Set-Content install.ps1

# --- PAL_DV_VCG-Deinterlacer_01.vpy ---
@'
import vapoursynth as vs
import havsfunc as haf

core = vs.core

# Input file
input_file = r'D:/VCG/PAL_DV.avi'

# Load source
# Try lsmas (L-SMASH Works) first
try:
    clip = core.lsmas.LWLibavSource(r'D:/VCG/PAL_DV.avi', stream_index=0, cache=0, fpsnum=25, fpsden=1)
except AttributeError:
    # Fall back to ffms2
    clip = core.ffms2.Source(r'D:/VCG/PAL_DV.avi')

# Deinterlace with QTGMC
# PAL DV (MiniDV) is Bottom Field First (BFF) - TFF=False
clip = haf.QTGMC(clip, Preset="Slow", TFF=False)

clip.set_output()
'@ | Set-Content PAL_DV_VCG-Deinterlacer_01.vpy
