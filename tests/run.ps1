# ============================================================================
#  Kroma test runner
#
#  Compiles and executes every tests/NN_*.pb suite with the PureBasic x64
#  compiler, then reports a summary. Exits with a non-zero code when any suite
#  fails to compile or reports a failure.
#
#  Usage:  powershell -ExecutionPolicy Bypass -File tests/run.ps1
# ============================================================================

param(
  [string]$Compiler = "C:\Program Files\PureBasic\Compilers\pbcompiler.exe",
  [string]$Filter = "*.pb"
)

$ErrorActionPreference = "Stop"
$testsDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $testsDir
Push-Location $testsDir

$files = Get-ChildItem -File -Filter $Filter | Where-Object { $_.Name -match '^\d+_' } | Sort-Object Name
if (-not $files) {
  Write-Host "No test files found in $testsDir" -ForegroundColor Yellow
  Pop-Location
  exit 1
}

$passed = 0
$failed = 0
$failedNames = @()

foreach ($file in $files) {
  $base = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
  $exe = Join-Path $testsDir "$base.exe"
  Write-Host ""
  Write-Host "=== $($file.Name) ===" -ForegroundColor Cyan

  & $Compiler $file.Name /OUTPUT $exe /CONSOLE | Out-Null
  if ($LASTEXITCODE -ne 0) {
    Write-Host "COMPILE FAILED ($($file.Name))" -ForegroundColor Red
    $failed++
    $failedNames += $file.Name
    continue
  }

  & $exe
  $runCode = $LASTEXITCODE
  if ($runCode -eq 0) {
    $passed++
  } else {
    Write-Host "RUN FAILED ($($file.Name), exit $runCode)" -ForegroundColor Red
    $failed++
    $failedNames += $file.Name
  }
}

Pop-Location

Write-Host ""
Write-Host "====================================================================="
Write-Host ("Suites: {0}  Passed: {1}  Failed: {2}" -f ($passed + $failed), $passed, $failed)
if ($failed -gt 0) {
  Write-Host ("Failed: " + ($failedNames -join ", ")) -ForegroundColor Red
  exit 1
}
Write-Host "All test suites passed." -ForegroundColor Green
exit 0
