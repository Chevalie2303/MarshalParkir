# =============================================================================
# build_release.ps1 — Build Flutter Web & Android APK (Fase 7)
# Tugas Ade Imron: Backend & Infrastruktur
# =============================================================================
# Cara pakai:
#   1. Pastikan file .env sudah berisi SUPABASE_URL dan SUPABASE_PUBLISHABLE_KEY
#   2. Jalankan: .\scripts\build_release.ps1
# =============================================================================

$ErrorActionPreference = "Stop"

if (-not (Test-Path ".env")) {
  Write-Host "File .env tidak ditemukan. Salin dari .env.example terlebih dahulu." -ForegroundColor Yellow
  exit 1
}

Write-Host "==> Menjalankan flutter pub get..." -ForegroundColor Cyan
flutter pub get

Write-Host "==> Menjalankan flutter analyze lib test..." -ForegroundColor Cyan
flutter analyze lib test

Write-Host "==> Menjalankan flutter test..." -ForegroundColor Cyan
flutter test

Write-Host "==> Build Flutter Web (release)..." -ForegroundColor Cyan
flutter build web --release --dart-define-from-file=.env

Write-Host "==> Build Android APK (release)..." -ForegroundColor Cyan
flutter build apk --release --dart-define-from-file=.env

Write-Host "Selesai! Output:" -ForegroundColor Green
Write-Host "  - Web : build/web"
Write-Host "  - APK : build/app/outputs/flutter-apk/app-release.apk"
