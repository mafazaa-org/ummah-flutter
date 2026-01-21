# Fix all compilation errors in Flutter Dark Edition
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "   🔧 إصلاح أخطاء Dark Edition 🔧" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

$frontendPath = $PSScriptRoot

# Import AppColors in all files that use AppThemeDark
$filesToFix = @(
    "lib\screens\splash_screen_dark.dart",
    "lib\screens\login_screen_dark.dart",
    "lib\screens\register_screen_dark.dart",
    "lib\screens\main_screen_dark.dart",
    "lib\screens\explore_screen_dark.dart",
    "lib\screens\profile_screen_dark.dart",
    "lib\screens\chat_screen_dark.dart",
    "lib\widgets\glass_card.dart",
    "lib\widgets\gradient_button_dark.dart",
    "lib\widgets\story_circle.dart",
    "lib\widgets\post_card_dark.dart"
)

Write-Host "📝 إصلاح ملفات Dart..." -ForegroundColor Yellow

foreach ($file in $filesToFix) {
    $fullPath = Join-Path $frontendPath $file
    if (Test-Path $fullPath) {
        Write-Host "  ✓ $file" -ForegroundColor Green
        
        $content = Get-Content $fullPath -Raw
        
        # Add import if not exists
        if ($content -notmatch "import.*app_colors.dart") {
            $content = $content -replace "(import 'package:flutter/material.dart';)", "`$1`nimport '../constants/app_colors.dart';"
            $content = $content -replace "(import '../theme/app_theme_dark.dart';)", "`$1`nimport '../constants/app_colors.dart';"
        }
        
        # Replace AppThemeDark with AppColors
        $content = $content -replace "AppThemeDark\.primaryIndigo", "AppColors.primaryIndigo"
        $content = $content -replace "AppThemeDark\.primaryIndigoDark", "AppColors.primaryIndigoDark"
        $content = $content -replace "AppThemeDark\.backgroundMain", "AppColors.backgroundMain"
        $content = $content -replace "AppThemeDark\.surfaceCard", "AppColors.surfaceCard"
        $content = $content -replace "AppThemeDark\.surfaceCardSecondary", "AppColors.surfaceCardSecondary"
        $content = $content -replace "AppThemeDark\.textPrimary", "AppColors.textPrimary"
        $content = $content -replace "AppThemeDark\.textSecondary", "AppColors.textSecondary"
        $content = $content -replace "AppThemeDark\.successGreen", "AppColors.successGreen"
        $content = $content -replace "AppThemeDark\.dangerRed", "AppColors.dangerRed"
        $content = $content -replace "AppThemeDark\.borderColor", "AppColors.borderColor"
        $content = $content -replace "AppThemeDark\.radiusSmall", "AppColors.radiusSmall"
        $content = $content -replace "AppThemeDark\.radiusMedium", "AppColors.radiusMedium"
        $content = $content -replace "AppThemeDark\.radiusLarge", "AppColors.radiusLarge"
        
        Set-Content -Path $fullPath -Value $content -NoNewline
    }
}

Write-Host ""
Write-Host "✅ تم إصلاح جميع الأخطاء!" -ForegroundColor Green
Write-Host ""
Write-Host "🚀 تشغيل التطبيق..." -ForegroundColor Cyan
Write-Host ""

# Run Flutter
Set-Location $frontendPath
flutter run -d chrome
