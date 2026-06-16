# Marketplace de Atas de Registro de Preços — MVP

MVP acadêmico demonstrando os fluxos principais de um marketplace de Atas de Registro de Preços para órgãos públicos.

## Arquitetura

- **Backend:** Python FastAPI + SQLAlchemy 2.0 + PostgreSQL + JWT
- **Frontend:** Flutter (Web + Android) com Riverpod, GoRouter e Dio
- **Deploy:** API local + Ngrok para exposição pública

Documentação completa em [`docs/ARQUITETURA.md`](docs/ARQUITETURA.md).  
**Setup local passo a passo:** [`docs/SETUP_LOCAL.md`](docs/SETUP_LOCAL.md)

## Usuários de Demonstração

| E-mail | Senha | Perfil |
|--------|-------|--------|
| admin@teste.com | 123456 | Administrador |
| comprador@teste.com | 123456 | Comprador |
| fornecedor@teste.com | 123456 | Fornecedor |

## Executar com Docker (recomendado — projeto completo)

> **Pré-requisito:** Docker Desktop aberto e rodando (ícone da baleia estável).

Na **raiz do repositório**:

```bash
copy .env.example .env   # Windows
# cp .env.example .env   # Linux/macOS

docker compose up --build
```

| Serviço | URL |
|---------|-----|
| Frontend Web | http://localhost:3000 |
| API | http://localhost:8000 |
| Swagger | http://localhost:8000/docs |

Na primeira execução, o Docker sobe PostgreSQL, aplica migrations, popula dados de demonstração e inicia API + frontend.

### Parar / limpar

```bash
docker compose down          # mantém dados do banco
docker compose down -v       # apaga volume do PostgreSQL
```

### Desenvolvimento (hot-reload só no backend)

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.yml up --build
```

### Deploy em outra máquina

1. Clone o repositório do GitHub
2. Instale Docker + Docker Compose
3. Copie `.env.example` para `.env` e ajuste `API_BASE_URL` para a URL pública da API (ex.: `http://SEU_IP:8000/api/v1`)
4. `docker compose up --build -d`

> **Importante:** `API_BASE_URL` é a URL que o **navegador** usa para chamar a API, não o hostname interno do Docker.

## Backend — Como executar (sem frontend Docker)

### Com Docker (só API + banco)

```bash
cd backend
docker compose up --build
```

A API estará disponível em `http://localhost:8000`  
Documentação Swagger: `http://localhost:8000/docs`

### Sem Docker

```bash
cd backend
python -m venv venv
venv\Scripts\activate        # Windows
pip install -r requirements.txt

# Configure PostgreSQL e crie o arquivo .env
copy .env.example .env

alembic upgrade head
python -m app.db.seed
uvicorn app.main:app --reload
```

## Frontend — Como executar

> Requer [Flutter SDK](https://flutter.dev/docs/get-started/install) instalado.

```bash
cd frontend_flutter

# Primeira vez: gera pastas android/web se necessário
flutter create . --platforms=android,web

flutter pub get

# Altere a URL da API em lib/core/config.dart
# Para Ngrok: https://xxxx.ngrok-free.app/api/v1

flutter run -d chrome    # Web
flutter run              # Android (emulador/dispositivo)
```

### Builds para apresentação

```bash
flutter build apk --release
flutter build web --release
```

## Exposição via Ngrok

```bash
# Com a API rodando na porta 8000
ngrok http 8000
```

Copie a URL gerada (ex: `https://abc123.ngrok-free.app`) e configure em:

```
frontend_flutter/lib/core/config.dart
static const String baseUrl = 'https://abc123.ngrok-free.app/api/v1';
```

Para Android físico, use a URL do Ngrok (não `localhost`).

## Fluxos Demonstrados

1. Login com diferentes perfis
2. Catálogo de itens com busca
3. Carrinho e criação de pedidos
4. Aprovação/rejeição de pedidos (Admin)
5. Atualização automática do saldo ao aprovar
6. Painel do fornecedor (itens + consumo)

## Evoluções Futuras

- Regras jurídicas avançadas de licitação
- Assinaturas digitais
- Workflow complexo de aprovação
- Dashboard analítico
- Controle de carona
- Notificações por e-mail
- Importação de planilhas Excel
- Integrações externas (PNCP, Compras.gov)
