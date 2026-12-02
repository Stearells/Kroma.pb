# ============================================================================
#  Kroma example builder
#
#  Compiles every examples/NN_*.pb with the PureBasic x64 compiler.  With
#  -Run each example is executed, its PNG output is checked, and the rendered
#  shots can be copied into the documentation site.
#
#  Usage:
#    powershell -ExecutionPolicy Bypass -File scripts/build_examples.ps1
#    powershell -ExecutionPolicy Bypass -File scripts/build_examples.ps1 -Run
#    powershell -ExecutionPolicy Bypass -File scripts/build_examples.ps1 -Run -UpdateDocs
# ============================================================================

param(
  [string]$Compiler = "C:\Program Files\PureBasic\Compilers\pbcompiler.exe",
  [string]$Filter = "*.pb",
  [switch]$Run,
  [switch]$UpdateDocs
)

$ErrorActionPreference = "Stop"
$scriptsDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $scriptsDir
$examplesDir = Join-Path $root "examples"
$outDir = Join-Path $examplesDir "out"

if (-not (Test-Path $Compiler)) {
  Write-Host "PureBasic compiler not found: $Compiler" -ForegroundColor Red
  exit 1
}

$files = Get-ChildItem -Path $examplesDir -File -Filter $Filter |
  Where-Object { $_.Name -match '^\d+_' } |
  Sort-Object Name

if (-not $files) {
  Write-Host "No example programs found in $examplesDir" -ForegroundColor Yellow
  exit 1
}

if ($Run) {
  New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

$compiled = 0
$ran = 0
$failed = 0
$failedNames = @()

Push-Location $examplesDir
try {
  foreach ($file in $files) {
    $base = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
    $exe = Join-Path $examplesDir "$base.exe"
    Write-Host ""
    Write-Host "=== $($file.Name) ===" -ForegroundColor Cyan

    & $Compiler $file.Name /OUTPUT $exe /CONSOLE | Out-Null
    if ($LASTEXITCODE -ne 0) {
      Write-Host "COMPILE FAILED ($($file.Name))" -ForegroundColor Red
      $failed++
      $failedNames += $file.Name
      continue
    }
    $compiled++

    if (-not $Run) {
      continue
    }

    $png = Join-Path $outDir "$base.png"
    if (Test-Path $png) { Remove-Item $png -Force }

    # The output-targets example opens real windows; smoke mode closes itself.
    $runArgs = @()
    if ($base -eq "11_outputs") { $runArgs += "--smoke" }

    & $exe @runArgs
    $runCode = $LASTEXITCODE
    if ($runCode -ne 0) {
      Write-Host "RUN FAILED ($($file.Name), exit $runCode)" -ForegroundColor Red
      $failed++
      $failedNames += $file.Name
      continue
    }

    if (-not (Test-Path $png) -or (Get-Item $png).Length -eq 0) {
      Write-Host "OUTPUT MISSING ($($file.Name) did not save $base.png)" -ForegroundColor Red
      $failed++
      $failedNames += $file.Name
      continue
    }

    $ran++
  }
}
finally {
  Pop-Location
}

if ($UpdateDocs) {
  $shotDir = Join-Path $root "docs/web/assets/shots"
  New-Item -ItemType Directory -Force -Path $shotDir | Out-Null
  foreach ($file in $files) {
    $base = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
    $png = Join-Path $outDir "$base.png"
    if (Test-Path $png) {
      Copy-Item $png (Join-Path $shotDir "$base.png") -Force
    }
  }
  Write-Host ""
  Write-Host "Updated documentation shots in docs/web/assets/shots" -ForegroundColor Green
}

Write-Host ""
Write-Host "====================================================================="
Write-Host ("Examples: {0}  Compiled: {1}  Run: {2}  Failed: {3}" -f $files.Count, $compiled, $ran, $failed)
if ($failed -gt 0) {
  Write-Host ("Failed: " + ($failedNames -join ", ")) -ForegroundColor Red
  exit 1
}
Write-Host "All examples compiled successfully." -ForegroundColor Green
exit 0
