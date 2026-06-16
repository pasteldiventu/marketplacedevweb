# Instala o Flutter em C:\src\flutter (Windows)
# Execute como Administrador se precisar remover clone errado em System32

$ErrorActionPreference = "Stop"
$flutterDir = "C:\src\flutter"
$wrongDir = "C:\WINDOWS\system32\flutter"

Write-Host "`n=== Instalacao do Flutter ===`n" -ForegroundColor Cyan

# Criar pasta correta
New-Item -ItemType Directory -Path "C:\src" -Force | Out-Null

# Avisar sobre clone incorreto
if (Test-Path $wrongDir) {
    Write-Host "[AVISO] Encontrado clone em $wrongDir (local errado)" -ForegroundColor Yellow
    Write-Host "        Recomendado: cancele o download (Ctrl+C) se ainda estiver rodando," -ForegroundColor Yellow
    Write-Host "        depois apague essa pasta manualmente como Administrador." -ForegroundColor Yellow
    Write-Host ""
}

if (Test-Path "$flutterDir\bin\flutter.bat") {
    Write-Host "[OK] Flutter ja instalado em $flutterDir" -ForegroundColor Green
} else {
    Write-Host "Clonando Flutter para $flutterDir ..." -ForegroundColor Cyan
    Write-Host "(Pode levar alguns minutos)`n"
    git clone https://github.com/flutter/flutter.git -b stable $flutterDir
}

# Adicionar ao PATH do usuario
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$flutterBin = "$flutterDir\bin"
if ($userPath -notlike "*$flutterBin*") {
    [Environment]::SetEnvironmentVariable("Path", "$userPath;$flutterBin", "User")
    $env:Path += ";$flutterBin"
    Write-Host "[OK] PATH atualizado com $flutterBin" -ForegroundColor Green
} else {
    Write-Host "[OK] PATH ja contem Flutter" -ForegroundColor Green
}

Write-Host "`nVerificando instalacao..." -ForegroundColor Cyan
& "$flutterDir\bin\flutter.bat" doctor

Write-Host "`n=== Proximo passo ===" -ForegroundColor Cyan
Write-Host "Feche e reabra o terminal, depois execute:"
Write-Host "  cd C:\Users\jpmmo\Documents\marketplace\frontend_flutter"
Write-Host "  flutter create . --platforms=android,web"
Write-Host "  flutter pub get"
Write-Host "  flutter run -d chrome"
Write-Host ""
