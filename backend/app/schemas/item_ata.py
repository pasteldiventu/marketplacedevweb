from decimal import Decimal

from pydantic import BaseModel, Field

from app.schemas.ata import AtaResponse
from app.schemas.common import OrmModel
from app.schemas.fornecedor import FornecedorResponse


class ItemAtaCreate(BaseModel):
    ata_id: int
    fornecedor_id: int
    numero_item: str = Field(min_length=1, max_length=20)
    descricao: str = Field(min_length=1)
    unidade_medida: str = Field(min_length=1, max_length=20)
    marca_modelo: str | None = Field(default=None, max_length=255)
    quantidade_total: Decimal = Field(gt=0)
    valor_unitario: Decimal = Field(gt=0)


class ItemAtaUpdate(BaseModel):
    ata_id: int | None = None
    fornecedor_id: int | None = None
    numero_item: str | None = Field(default=None, min_length=1, max_length=20)
    descricao: str | None = Field(default=None, min_length=1)
    unidade_medida: str | None = Field(default=None, min_length=1, max_length=20)
    marca_modelo: str | None = Field(default=None, max_length=255)
    quantidade_total: Decimal | None = Field(default=None, gt=0)
    saldo_disponivel: Decimal | None = Field(default=None, ge=0)
    valor_unitario: Decimal | None = Field(default=None, gt=0)


class ItemAtaResponse(OrmModel):
    id: int
    ata_id: int
    fornecedor_id: int
    numero_item: str
    descricao: str
    unidade_medida: str
    marca_modelo: str | None
    quantidade_total: Decimal
    saldo_disponivel: Decimal
    valor_unitario: Decimal
    fornecedor: FornecedorResponse | None = None
    ata: AtaResponse | None = None
    consumo: Decimal | None = None
