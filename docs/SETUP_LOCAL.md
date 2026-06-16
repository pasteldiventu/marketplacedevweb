# Setup Local — Windows

Guia passo a passo para rodar o MVP na sua máquina.

## Status atual da sua máquina

| Ferramenta | Situação | Ação necessária |
|------------|----------|-----------------|
| Docker | Instalado, mas **não está rodando** | Abrir Docker Desktop e aguardar iniciar |
| Python | Disponível via `py` (3.14.3) | Usar Docker (recomendado) ou `py` localmente |
| Flutter | **Não instalado** | Instalar SDK (passo 3) |

---

## Passo 1 — Iniciar o Docker Desktop

1. Abra o **Docker Desktop** pelo menu Iniciar.
2. Aguarde o ícone da baleia ficar **verde/estável** (pode levar 1–2 minutos).
3. Confirme no terminal:

```powershell
docker info
```

Se aparecer informações do servidor (não erro de `docker_engine`), está pronto.

---

## Passo 2 — Subir o projeto completo (recomendado)

Na **raiz** do repositório:

```powershell
cd C:\Users\jpmmo\Documents\marketplace
Copy-Item .env.example .env
docker compose up --build
```

| Serviço | URL |
|---------|-----|
| Frontend Web | http://localhost:3000 |
| API | http://localhost:8000 |
| Swagger | http://localhost:8000/docs |

### Alternativa — só Backend (API + PostgreSQL)

```powershell
cd C:\Users\jpmmo\Documents\marketplace\backend
docker compose up --build
```

**Na primeira execução**, o Docker vai:
- Baixar imagens do PostgreSQL, Python, Flutter e Nginx
- Rodar migrations (Alembic)
- Popular dados de demonstração (seed)
- Iniciar a API na porta **8000** e o frontend na porta **3000**

### Verificar se funcionou

Abra no navegador:
- Health: http://localhost:8000/health
- Swagger: http://localhost:8000/docs

Teste de login (PowerShell):

```powershell
Invoke-RestMethod -Method POST `
  -Uri "http://localhost:8000/api/v1/auth/login" `
  -ContentType "application/json" `
  -Body '{"email":"comprador@teste.com","password":"123456"}'
```

Deve retornar `access_token` e dados do usuário.

### Parar o projeto

```powershell
# Na raiz (stack completo)
cd C:\Users\jpmmo\Documents\marketplace
docker compose down
```

Para parar e apagar os dados do banco:

```powershell
docker compose down -v
```

---

## Passo 3 — Instalar o Flutter

### Opção A — Via Git (recomendado)

```powershell
# Criar pasta e clonar
cd C:\src
git clone https://github.com/flutter/flutter.git -b stable

# Adicionar ao PATH (sessão atual)
$env:Path += ";C:\src\flutter\bin"

# Adicionar permanentemente (PowerShell como usuário)
[Environment]::SetEnvironmentVariable(
  "Path",
  $env:Path + ";C:\src\flutter\bin",
  "User"
)
```

Feche e reabra o terminal, depois:

```powershell
flutter doctor
```

### Opção B — Download manual

1. Baixe em: https://docs.flutter.dev/get-started/install/windows
2. Extraia para `C:\src\flutter`
3. Adicione `C:\src\flutter\bin` ao PATH do Windows

### Dependências que o `flutter doctor` pode pedir

- **Android Studio** — para build APK e emulador Android
- **Chrome** — para Flutter Web (você provavelmente já tem)
- **Visual Studio Build Tools** — opcional para Windows desktop

Para o MVP, o mínimo é: **Flutter SDK + Chrome**.

---

## Passo 4 — Configurar e rodar o Frontend

```powershell
cd C:\Users\jpmmo\Documents\marketplace\frontend_flutter

# Gera estrutura android/web (primeira vez)
flutter create . --platforms=android,web

flutter pub get
```

### URL da API

O arquivo `lib/core/config.dart` já aponta para desenvolvimento local:

```dart
static const String baseUrl = 'http://localhost:8000/api/v1';
```

Isso funciona para **Flutter Web no Chrome**. Não altere enquanto estiver testando localmente no navegador.

### Rodar no navegador

```powershell
flutter run -d chrome
```

### Rodar no Android (emulador ou celular)

1. Conecte o dispositivo ou inicie um emulador no Android Studio
2. `flutter devices` — liste dispositivos
3. `flutter run` — escolha o Android

> **Celular físico:** `localhost` não funciona. Use o IP da sua máquina na rede Wi‑Fi:
>
> ```dart
> static const String baseUrl = 'http://192.168.X.X:8000/api/v1';
> ```
>
> Descubra o IP com `ipconfig` (procure IPv4 do Wi‑Fi).

---

## Passo 5 — Build para apresentação

Com tudo funcionando:

```powershell
# APK para distribuir ao grupo
flutter build apk --release
# Saída: build\app\outputs\flutter-apk\app-release.apk

# Web para abrir no navegador
flutter build web --release
# Saída: build\web\
```

Para servir a versão web localmente:

```powershell
cd build\web
python -m http.server 8080
# ou, se python não funcionar:
py -m http.server 8080
```

Acesse: http://localhost:8080

---

## Passo 6 — Ngrok (apresentação em sala)

Quando precisar expor a API para celulares fora da sua rede:

```powershell
# Instalar ngrok: https://ngrok.com/download
ngrok http 8000
```

Copie a URL HTTPS gerada e atualize `config.dart`:

```dart
static const String baseUrl = 'https://SUA-URL.ngrok-free.app/api/v1';
```

Recompile o APK ou recarregue o Web após alterar.

---

## Script auxiliar

Execute na raiz do projeto para checar pré-requisitos:

```powershell
.\scripts\check-setup.ps1
```

---

## Problemas comuns

### `docker_engine` não encontrado
→ Docker Desktop não está aberto. Abra e aguarde iniciar.

### `flutter` não reconhecido
→ Flutter não está no PATH. Reinstale ou adicione `C:\src\flutter\bin`.

### Erro de conexão no app Flutter Web
→ Backend não está rodando. Confirme http://localhost:8000/health

### CORS / conexão recusada no Android
→ Troque `localhost` pelo IP da máquina ou URL do Ngrok.

### Porta 5432 já em uso
→ Outro PostgreSQL local ocupando a porta. Pare o serviço ou altere a porta no `docker-compose.yml`:

```yaml
ports:
  - "5433:5432"
```

---

## Ordem recomendada para primeiro teste

1. Abrir Docker Desktop
2. `Copy-Item .env.example .env` e `docker compose up --build` na **raiz** do projeto
3. Testar http://localhost:3000 e http://localhost:8000/docs
4. Login com `comprador@teste.com` / `123456`

### Desenvolvimento Flutter nativo (opcional)

5. Instalar Flutter + `flutter doctor`
6. `flutter create . --platforms=android,web` no `frontend_flutter/`
7. `flutter pub get` + `flutter run -d chrome`
