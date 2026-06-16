from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

import app.db.base  # noqa: F401 — registra todos os models no SQLAlchemy
from app.api import atas, auth, fornecedores, itens, pedidos
from app.core.config import settings
from app.core.exceptions import register_exception_handlers

app = FastAPI(
    title="Marketplace de Atas de Registro de Preços",
    description="MVP acadêmico - API REST",
    version="1.0.0",
)

origins = (
    ["*"]
    if settings.CORS_ORIGINS == "*"
    else [o.strip() for o in settings.CORS_ORIGINS.split(",")]
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

register_exception_handlers(app)

prefix = settings.API_V1_PREFIX
app.include_router(auth.router, prefix=prefix)
app.include_router(fornecedores.router, prefix=prefix)
app.include_router(atas.router, prefix=prefix)
app.include_router(itens.router, prefix=prefix)
app.include_router(pedidos.router, prefix=prefix)


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}
