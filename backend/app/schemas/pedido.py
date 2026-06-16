from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, Field

from app.models.pedido import PedidoStatus
from app.schemas.common import OrmModel
from app.schemas.item_ata import ItemAtaResponse


class PedidoItemCreate(BaseModel):
    item_ata_id: int
    quantidade: Decimal = Field(gt=0)


class PedidoCreate(BaseModel):
    itens: list[PedidoItemCreate] = Field(min_length=1)


class PedidoItemResponse(OrmModel):
    id: int
    item_ata_id: int
    quantidade: Decimal
    valor_unitario: Decimal
    item_ata: ItemAtaResponse | None = None


class PedidoResponse(OrmModel):
    id: int
    user_id: int
    status: PedidoStatus
    valor_total: Decimal
    created_at: datetime
    itens: list[PedidoItemResponse] = []
