# ============================================================================
#  Kroma benchmark runner
#
#  Compiles and executes every bench/NN_*.pb benchmark with the PureBasic x64
#  compiler. A benchmark succeeds when it prints "BENCH: OK".
#
#  Usage:  powershell -ExecutionPolicy Bypass -File bench/run.ps1
# ============================================================================

param(
  [string]$Compiler = "C:\Program Files\PureBasic\Compilers\pbcompiler.exe",
  [string]$Filter = "*.pb"
)

$ErrorActionPreference = "Stop"
$benchDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location $benchDir

$files = Get-ChildItem -File -Filter $Filter | Where-Object { $_.Name -match '^\d+_' } | Sort-Object Name
if (-not $files) {
  Write-Host "No benchmark files found in $benchDir" -ForegroundColor Yellow
  Pop-Location
  exit 1
}

$passed = 0
$failed = 0
$failedNames = @()

foreach ($file in $files) {
  $base = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
  $exe = Join-Path $benchDir "$base.exe"
  Write-Host ""
  Write-Host "=== $($file.Name) ===" -ForegroundColor Cyan

  & $Compiler $file.Name /OUTPUT $exe /CONSOLE | Out-Null
  if ($LASTEXITCODE -ne 0) {
    Write-Host "COMPILE FAILED ($($file.Name))" -ForegroundColor Red
    $failed++
    $failedNames += $file.Name
    continue
  }

  $output = & $exe 2>&1
  $output | ForEach-Object { Write-Host $_ }
  if (($output -join "`n") -match "BENCH: OK") {
    $passed++
  } else {
    Write-Host "RUN FAILED ($($file.Name))" -ForegroundColor Red
    $failed++
    $failedNames += $file.Name
  }
}

Pop-Location

Write-Host ""
Write-Host "====================================================================="
Write-Host ("Benchmarks: {0}  Passed: {1}  Failed: {2}" -f ($passed + $failed), $passed, $failed)
if ($failed -gt 0) {
  Write-Host ("Failed: " + ($failedNames -join ", ")) -ForegroundColor Red
  exit 1
}
Write-Host "All benchmarks completed." -ForegroundColor Green
exit 0
