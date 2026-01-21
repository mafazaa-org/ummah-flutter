# PowerShell script to add Flutter to PATH
# Run this as Administrator

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Add Flutter to PATH" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Default path (Desktop)
$defaultPath = "$env:USERPROFILE\Desktop\flutter"
$flutterPath = Read-Host "Enter Flutter path (default: $defaultPath)"

if ([string]::IsNullOrWhiteSpace($flutterPath)) {
    $flutterPath = $defaultPath
}

# Check if Flutter exists
$flutterBin = Join-Path $flutterPath "bin\flutter.bat"
if (-not (Test-Path $flutterBin)) {
    Write-Host "Error: Flutter not found at $flutterPath" -ForegroundColor Red
    Write-Host "Please check the path and try again." -ForegroundColor Red
    pause
    exit 1
}

Write-Host ""
Write-Host "Flutter found at: $flutterPath" -ForegroundColor Green
Write-Host ""

$flutterBinPath = Join-Path $flutterPath "bin"

# Get current PATH
$currentPath = [Environment]::GetEnvironmentVariable("Path", "User")

# Check if already in PATH
if ($currentPath -like "*$flutterBinPath*") {
    Write-Host "Flutter is already in PATH!" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Current PATH includes: $flutterBinPath" -ForegroundColor Green
} else {
    # Add to PATH
    $newPath = $currentPath + ";$flutterBinPath"
    [Environment]::SetEnvironmentVariable("Path", $newPath, "User")
    Write-Host "[OK] Flutter has been added to PATH!" -ForegroundColor Green
}

Write-Host ""
Write-Host "IMPORTANT: Close this window and open a NEW PowerShell window." -ForegroundColor Yellow
Write-Host "Then run: flutter --version" -ForegroundColor Yellow
Write-Host ""
Write-Host "To test now, run:" -ForegroundColor Cyan
Write-Host "  `$env:Path += `";$flutterBinPath`"" -ForegroundColor White
Write-Host "  flutter --version" -ForegroundColor White
Write-Host ""

pause
