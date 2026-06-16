# Arquitetura MVP — Marketplace de Atas de Registro de Preços

## 1. Modelagem do Banco de Dados

### 1.1 Diagrama ER

```
┌─────────────┐       ┌──────────────┐       ┌─────────────┐
│    users    │       │  fornecedores │       │    atas     │
├─────────────┤       ├──────────────┤       ├─────────────┤
│ id (PK)     │       │ id (PK)      │       │ id (PK)     │
│ name        │       │ cnpj (UQ)    │       │ numero_ata  │
│ email (UQ)  │       │ razao_social │       │ processo... │
│ password_h  │       │ telefone     │       │ orgao_ger.. │
│ role        │       │ email        │       │ data_pub... │
│ fornecedor_id│──┐    └──────┬───────┘       │ vigencia... │
└──────┬──────┘  │           │               └──────┬──────┘
       │         │           │                      │
       │         └───────────┼──────────────────────┘
       │                     │
       │              ┌──────▼───────┐
       │              │  itens_ata   │
       │              ├──────────────┤
       │              │ id (PK)      │
       │              │ ata_id (FK)  │
       │              │ fornecedor_id│
       │              │ numero_item  │
       │              │ descricao    │
       │              │ unidade_med  │
       │              │ marca_modelo │
       │              │ qtd_total    │
       │              │ saldo_disp   │
       │              │ valor_unit   │
       │              └──────┬───────┘
       │                     │
       │              ┌──────▼───────┐
       │              │ pedido_itens │
       │              ├──────────────┤
       │              │ id (PK)      │
       │              │ pedido_id(FK)│
       │              │ item_ata_id  │
       │              │ quantidade   │
       │              │ valor_unit   │
       │              └──────┬───────┘
       │                     │
       │              ┌──────▼───────┐
       └──────────────│   pedidos    │
                      ├──────────────┤
                      │ id (PK)      │
                      │ user_id (FK) │
                      │ status       │
                      │ valor_total  │
                      │ created_at   │
                      └──────────────┘
```

### 1.2 Tabelas e Constraints


| Tabela       | Coluna                  | Tipo                              | Constraints                                       |
| ------------ | ----------------------- | --------------------------------- | ------------------------------------------------- |
| users        | id                      | SERIAL                            | PK                                                |
|              | name                    | VARCHAR(255)                      | NOT NULL                                          |
|              | email                   | VARCHAR(255)                      | NOT NULL, UNIQUE                                  |
|              | password_hash           | VARCHAR(255)                      | NOT NULL                                          |
|              | role                    | ENUM(ADMIN,BUYER,SUPPLIER)        | NOT NULL                                          |
|              | fornecedor_id           | INT                               | FK → fornecedores, NULL (obrigatório se SUPPLIER) |
| fornecedores | id                      | SERIAL                            | PK                                                |
|              | cnpj                    | VARCHAR(18)                       | NOT NULL, UNIQUE                                  |
|              | razao_social            | VARCHAR(255)                      | NOT NULL                                          |
|              | telefone                | VARCHAR(20)                       | NULL                                              |
|              | email                   | VARCHAR(255)                      | NULL                                              |
| atas         | id                      | SERIAL                            | PK                                                |
|              | numero_ata              | VARCHAR(50)                       | NOT NULL, UNIQUE                                  |
|              | processo_administrativo | VARCHAR(100)                      | NOT NULL                                          |
|              | orgao_gerenciador       | VARCHAR(255)                      | NOT NULL                                          |
|              | data_publicacao         | DATE                              | NOT NULL                                          |
|              | vigencia_meses          | INT                               | NOT NULL, CHECK > 0                               |
| itens_ata    | id                      | SERIAL                            | PK                                                |
|              | ata_id                  | INT                               | FK → atas, NOT NULL                               |
|              | fornecedor_id           | INT                               | FK → fornecedores, NOT NULL                       |
|              | numero_item             | VARCHAR(20)                       | NOT NULL                                          |
|              | descricao               | TEXT                              | NOT NULL                                          |
|              | unidade_medida          | VARCHAR(20)                       | NOT NULL                                          |
|              | marca_modelo            | VARCHAR(255)                      | NULL                                              |
|              | quantidade_total        | NUMERIC(15,2)                     | NOT NULL, CHECK > 0                               |
|              | saldo_disponivel        | NUMERIC(15,2)                     | NOT NULL, CHECK >= 0                              |
|              | valor_unitario          | NUMERIC(15,2)                     | NOT NULL, CHECK > 0                               |
| pedidos      | id                      | SERIAL                            | PK                                                |
|              | user_id                 | INT                               | FK → users, NOT NULL                              |
|              | status                  | ENUM(PENDENTE,APROVADO,REJEITADO) | NOT NULL, DEFAULT PENDENTE                        |
|              | valor_total             | NUMERIC(15,2)                     | NOT NULL                                          |
|              | created_at              | TIMESTAMPTZ                       | NOT NULL, DEFAULT NOW()                           |
| pedido_itens | id                      | SERIAL                            | PK                                                |
|              | pedido_id               | INT                               | FK → pedidos, NOT NULL                            |
|              | item_ata_id             | INT                               | FK → itens_ata, NOT NULL                          |
|              | quantidade              | NUMERIC(15,2)                     | NOT NULL, CHECK > 0                               |
|              | valor_unitario          | NUMERIC(15,2)                     | NOT NULL                                          |


### 1.3 Índices

- [x] `users.email` — UNIQUE
- [x] `fornecedores.cnpj` — UNIQUE
- [x] `atas.numero_ata` — UNIQUE
- [x] `itens_ata.ata_id` — INDEX
- [x] `itens_ata.fornecedor_id` — INDEX
- [x] `itens_ata.descricao` — GIN/trigram ou ILIKE (busca)
- [x] `pedidos.user_id` — INDEX
- [x] `pedidos.status` — INDEX
- [x] `pedido_itens.pedido_id` — INDEX

---

## 2. Endpoints da API

Base URL: `/api/v1`  
Autenticação: `Authorization: Bearer <JWT>` em **todos** os endpoints (exceto login).

### 2.1 Auth


| Método | Rota          | Descrição          | Roles   |
| ------ | ------------- | ------------------ | ------- |
| POST   | `/auth/login` | Login, retorna JWT | Público |


**Request:** `{ "email": "...", "password": "..." }`  
**Response:** `{ "access_token": "...", "token_type": "bearer", "user": {...} }`

### 2.2 Fornecedores (CRUD)


| Método | Rota                 | Descrição         | Roles                     |
| ------ | -------------------- | ----------------- | ------------------------- |
| GET    | `/fornecedores`      | Listar (paginado) | ADMIN                     |
| GET    | `/fornecedores/{id}` | Detalhe           | ADMIN, SUPPLIER (próprio) |
| POST   | `/fornecedores`      | Criar             | ADMIN                     |
| PUT    | `/fornecedores/{id}` | Atualizar         | ADMIN                     |
| DELETE | `/fornecedores/{id}` | Remover           | ADMIN                     |


**Query params (listagem):** `page`, `size`, `search` (razão social ou CNPJ)

### 2.3 Atas (CRUD)


| Método | Rota         | Descrição         | Roles |
| ------ | ------------ | ----------------- | ----- |
| GET    | `/atas`      | Listar (paginado) | ADMIN |
| GET    | `/atas/{id}` | Detalhe           | ADMIN |
| POST   | `/atas`      | Criar             | ADMIN |
| PUT    | `/atas/{id}` | Atualizar         | ADMIN |
| DELETE | `/atas/{id}` | Remover           | ADMIN |


### 2.4 Itens da Ata (CRUD + Catálogo)


| Método | Rota          | Descrição                  | Roles                  |
| ------ | ------------- | -------------------------- | ---------------------- |
| GET    | `/itens`      | Catálogo com filtros       | ADMIN, BUYER, SUPPLIER |
| GET    | `/itens/{id}` | Detalhe do item            | ADMIN, BUYER, SUPPLIER |
| POST   | `/itens`      | Criar item                 | ADMIN                  |
| PUT    | `/itens/{id}` | Atualizar item             | ADMIN                  |
| DELETE | `/itens/{id}` | Remover item               | ADMIN                  |
| GET    | `/itens/meus` | Itens do fornecedor logado | SUPPLIER               |


**Query params (catálogo):**

- `page`, `size`
- `descricao` — busca textual
- `fornecedor_id` — filtro por fornecedor
- `preco_min`, `preco_max` — faixa de preço

### 2.5 Pedidos


| Método | Rota                     | Descrição                       | Roles                                          |
| ------ | ------------------------ | ------------------------------- | ---------------------------------------------- |
| POST   | `/pedidos`               | Criar pedido de adesão          | BUYER                                          |
| GET    | `/pedidos/meus`          | Meus pedidos                    | BUYER                                          |
| GET    | `/pedidos`               | Todos os pedidos (admin)        | ADMIN                                          |
| GET    | `/pedidos/fornecedor`    | Pedidos com itens do fornecedor | SUPPLIER                                       |
| GET    | `/pedidos/{id}`          | Detalhe do pedido               | BUYER (próprio), ADMIN, SUPPLIER (relacionado) |
| PATCH  | `/pedidos/{id}/aprovar`  | Aprovar pedido                  | ADMIN                                          |
| PATCH  | `/pedidos/{id}/rejeitar` | Rejeitar pedido                 | ADMIN                                          |


**POST /pedidos Request:**

```json
{
  "itens": [
    { "item_ata_id": 1, "quantidade": 10 }
  ]
}
```

### 2.6 Paginação Padrão

**Response envelope:**

```json
{
  "items": [...],
  "total": 100,
  "page": 1,
  "size": 20,
  "pages": 5
}
```

### 2.7 Códigos de Erro


| Código | Situação                             |
| ------ | ------------------------------------ |
| 400    | Validação / regra de negócio violada |
| 401    | Token ausente ou inválido            |
| 403    | Role insuficiente                    |
| 404    | Recurso não encontrado               |
| 422    | Erro de validação Pydantic           |


---

## 3. Fluxos de Negócio

### 3.1 Fluxo de Autenticação

```
[Flutter] → POST /auth/login → [FastAPI]
                ↓
         Valida credenciais
                ↓
         Gera JWT (sub=user_id, role)
                ↓
[Flutter] ← access_token + user
                ↓
    Salva token em SharedPreferences
                ↓
    Redireciona por role:
      ADMIN  → Painel Admin
      BUYER  → Catálogo
      SUPPLIER → Painel Fornecedor
```

### 3.2 Fluxo do Comprador (BUYER)

```
Login → Catálogo (GET /itens)
          ↓ busca/filtros
        Detalhe Item (GET /itens/{id})
          ↓ adicionar ao carrinho (local)
        Carrinho (estado local Provider/Riverpod)
          ↓ validar quantidade ≤ saldo
        POST /pedidos
          ↓ status = PENDENTE
        Meus Pedidos (GET /pedidos/meus)
```

### 3.3 Fluxo de Aprovação (ADMIN)

```
Login → Painel Admin → GET /pedidos?status=PENDENTE
          ↓
        PATCH /pedidos/{id}/aprovar
          ↓ transação:
            1. Verifica status = PENDENTE
            2. Para cada item: saldo -= quantidade
            3. status = APROVADO
          ↓
        OU PATCH /pedidos/{id}/rejeitar
          ↓ status = REJEITADO (saldo inalterado)
```

### 3.4 Fluxo do Fornecedor (SUPPLIER)

```
Login → GET /itens/meus (seus itens + saldo/consumo)
          ↓
        GET /pedidos/fornecedor (pedidos com seus itens)
          ↓
        Visualiza consumo = quantidade_total - saldo_disponivel
```

### 3.5 Regras de Negócio (Checklist)

- [ ] RN-01: Quantidade solicitada ≤ saldo_disponivel
- [ ] RN-02: Aprovação decrementa saldo de cada ItemAta
- [ ] RN-03: Rejeição não altera saldo
- [ ] RN-04: Não aprovar pedido já APROVADO
- [ ] RN-05: Não aprovar pedido REJEITADO
- [ ] RN-06: Não rejeitar pedido já APROVADO/REJEITADO
- [ ] RN-07: Todos endpoints exigem JWT (exceto login)
- [ ] RN-08: BUYER só vê seus próprios pedidos
- [ ] RN-09: SUPPLIER vê apenas itens/pedidos relacionados

---

## 4. Arquitetura de Software

### 4.1 Backend (Repository + Service)

```
Request → Router (api/) → Service (services/) → Repository (repositories/) → DB
                ↓                    ↓
           Depends(auth)      Regras de negócio
                ↓
           Schema (schemas/) ← Model (models/)
```

### 4.2 Frontend Flutter

```
main.dart → GoRouter → Screens
                ↓
         Providers (Riverpod)
                ↓
         Services (Dio + JWT interceptor)
                ↓
         SharedPreferences (token)
```

### 4.3 Navegação Adaptável


| Tela grande (≥600px)    | Tela pequena (<600px) |
| ----------------------- | --------------------- |
| NavigationRail + Drawer | BottomNavigationBar   |
| DataTable               | Cards                 |
| Layout horizontal       | Layout vertical       |


---

## 5. Backlog de Implementação

### Fase 1 — Infraestrutura Backend

- [ ] Estrutura de pastas backend/
- [ ] docker-compose.yml (PostgreSQL + API)
- [ ] Configuração core (settings, security, exceptions)
- [ ] Conexão SQLAlchemy 2.0 + session
- [ ] Alembic init + migration inicial
- [ ] Seed de usuários e dados de demonstração

### Fase 2 — Backend Domínio

- [ ] Models SQLAlchemy (User, Fornecedor, Ata, ItemAta, Pedido, PedidoItem)
- [ ] Schemas Pydantic v2
- [ ] Repositories (CRUD + queries com filtros)
- [ ] Services (regras de negócio)
- [ ] Auth JWT (login, dependency get_current_user, role guards)
- [ ] Routers (auth, fornecedores, atas, itens, pedidos)
- [ ] Tratamento centralizado de exceções
- [ ] Paginação genérica

### Fase 3 — Frontend Base

- [ ] Projeto Flutter (web + android)
- [ ] Dependências (dio, riverpod, go_router, shared_preferences)
- [ ] Models Dart
- [ ] ApiService com interceptor JWT
- [ ] AuthProvider + persistência token
- [ ] GoRouter com guards por role
- [ ] Layout adaptável (responsive shell)

### Fase 4 — Telas Flutter

- [ ] Login
- [ ] Catálogo (busca + filtros)
- [ ] Detalhe do Item
- [ ] Carrinho (estado local)
- [ ] Meus Pedidos (BUYER)
- [ ] Painel Admin (aprovar/rejeitar)
- [ ] Painel Fornecedor (itens + consumo)

### Fase 5 — Integração e Deploy

- [ ] Testar fluxo completo local
- [ ] Documentar uso do Ngrok
- [ ] Build APK + Web
- [ ] README com instruções

### Evoluções Futuras (fora do MVP)

- [ ] Regras jurídicas avançadas de licitação
- [ ] Assinaturas digitais
- [ ] Workflow complexo de aprovação
- [ ] Dashboard analítico avançado
- [ ] Controle de carona completo
- [ ] Notificações por email
- [ ] Importação de planilhas Excel
- [ ] Integrações externas (PNCP, Compras.gov)

---

## 6. Usuários de Demonstração (Seed)


| Email                                               | Senha  | Role     |
| --------------------------------------------------- | ------ | -------- |
| [admin@teste.com](mailto:admin@teste.com)           | 123456 | ADMIN    |
| [comprador@teste.com](mailto:comprador@teste.com)   | 123456 | BUYER    |
| [fornecedor@teste.com](mailto:fornecedor@teste.com) | 123456 | SUPPLIER |


---

## 7. Stack de Deploy

```
┌──────────────┐     ┌─────────────┐     ┌──────────────┐
│ Flutter APK  │────▶│   Ngrok     │────▶│  FastAPI     │
│ Flutter Web  │     │  (túnel)    │     │  :8000       │
└──────────────┘     └─────────────┘     └──────┬───────┘
                                                 │
                                          ┌──────▼───────┐
                                          │ PostgreSQL   │
                                          │  :5432       │
                                          └──────────────┘
```

