# Verifica pré-requisitos do setup local (Windows)
$ErrorActionPreference = "Continue"

Write-Host "`n=== Marketplace Atas - Verificacao de Setup ===`n" -ForegroundColor Cyan

function Test-Command($name) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) {
        Write-Host "[OK] $name encontrado: $($cmd.Source)" -ForegroundColor Green
        return $true
    }
    Write-Host "[FALTA] $name nao encontrado no PATH" -ForegroundColor Red
    return $false
}

# Docker
$dockerOk = Test-Command "docker"
if ($dockerOk) {
    $dockerInfo = docker info 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Docker daemon esta rodando" -ForegroundColor Green
    } else {
        Write-Host "[AVISO] Docker instalado mas daemon NAO esta rodando" -ForegroundColor Yellow
        Write-Host "        Abra o Docker Desktop e aguarde iniciar." -ForegroundColor Yellow
    }
}

# Flutter
$flutterOk = Test-Command "flutter"
if ($flutterOk) {
    flutter --version
    Write-Host ""
    flutter doctor
}

# Python
$pyOk = Test-Command "py"
if (-not (Test-Command "python")) {
    if ($pyOk) {
        Write-Host "[OK] Python disponivel via 'py'" -ForegroundColor Green
        py --version
    }
}

# Backend health
Write-Host "`n--- Testando API local ---" -ForegroundColor Cyan
try {
    $health = Invoke-RestMethod -Uri "http://localhost:8000/health" -TimeoutSec 3
    Write-Host "[OK] API respondendo: $($health.status)" -ForegroundColor Green
} catch {
    Write-Host "[AVISO] API nao esta rodando em http://localhost:8000" -ForegroundColor Yellow
    Write-Host "        Execute: cd backend; docker compose up --build" -ForegroundColor Yellow
}

Write-Host "`n=== Proximos passos ===" -ForegroundColor Cyan
Write-Host "Guia completo: docs\SETUP_LOCAL.md`n"

if (-not $dockerOk) { Write-Host "1. Instale Docker Desktop: https://www.docker.com/products/docker-desktop/" }
if (-not $flutterOk) { Write-Host "2. Instale Flutter: https://docs.flutter.dev/get-started/install/windows" }
Write-Host "3. Suba o backend:  cd backend; docker compose up --build"
Write-Host "4. Rode o frontend: cd frontend_flutter; flutter create . --platforms=android,web; flutter pub get; flutter run -d chrome"
Write-Host ""
