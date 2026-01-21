# PowerShell script to find and add Flutter to PATH

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "  Find Flutter on Desktop" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

$desktopPath = [Environment]::GetFolderPath("Desktop")
Write-Host "Desktop path: $desktopPath" -ForegroundColor Yellow
Write-Host ""

# Possible Flutter locations
$possiblePaths = @(
    "$desktopPath\flutter",
    "$desktopPath\flutter_windows",
    "$desktopPath\flutter-sdk",
    "$desktopPath\Flutter",
    "$desktopPath\FLUTTER"
)

$flutterPath = $null

# Check common locations
foreach ($path in $possiblePaths) {
    $flutterBin = Join-Path $path "bin\flutter.bat"
    if (Test-Path $flutterBin) {
        $flutterPath = $path
        Write-Host "[FOUND] Flutter at: $flutterPath" -ForegroundColor Green
        break
    }
}

# If not found, search in Desktop subdirectories
if (-not $flutterPath) {
    Write-Host "Searching in Desktop subdirectories..." -ForegroundColor Yellow
    Write-Host ""
    
    $desktopFolders = Get-ChildItem -Path $desktopPath -Directory -ErrorAction SilentlyContinue
    
    foreach ($folder in $desktopFolders) {
        $flutterBin = Join-Path $folder.FullName "bin\flutter.bat"
        if (Test-Path $flutterBin) {
            $flutterPath = $folder.FullName
            Write-Host "[FOUND] Flutter at: $flutterPath" -ForegroundColor Green
            break
        }
    }
}

# If still not found, ask user
if (-not $flutterPath) {
    Write-Host "[NOT FOUND] Flutter not found on Desktop" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please check:" -ForegroundColor Yellow
    Write-Host "1. Is Flutter extracted on Desktop?" -ForegroundColor Yellow
    Write-Host "2. What is the exact folder name?" -ForegroundColor Yellow
    Write-Host ""
    
    # List Desktop folders
    Write-Host "Desktop folders:" -ForegroundColor Cyan
    $desktopFolders = Get-ChildItem -Path $desktopPath -Directory -ErrorAction SilentlyContinue
    foreach ($folder in $desktopFolders) {
        Write-Host "  - $($folder.Name)" -ForegroundColor White
    }
    Write-Host ""
    
    $flutterPath = Read-Host "Enter the full path to Flutter folder"
    
    $flutterBin = Join-Path $flutterPath "bin\flutter.bat"
    if (-not (Test-Path $flutterBin)) {
        Write-Host "Error: Flutter not found at $flutterPath" -ForegroundColor Red
        Write-Host "Please check the path and try again." -ForegroundColor Red
        pause
        exit 1
    }
}

Write-Host ""
Write-Host "Flutter path: $flutterPath" -ForegroundColor Green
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
    Write-Host "[SUCCESS] Flutter has been added to PATH!" -ForegroundColor Green
    Write-Host "Added: $flutterBinPath" -ForegroundColor Green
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
