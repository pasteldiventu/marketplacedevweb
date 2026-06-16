from decimal import Decimal

from sqlalchemy.orm import Session

from app.core.exceptions import NotFoundException
from app.repositories.item_ata_repository import ItemAtaRepository
from app.schemas.common import PaginatedResponse
from app.schemas.item_ata import ItemAtaCreate, ItemAtaResponse, ItemAtaUpdate


def _to_item_response(item) -> ItemAtaResponse:
    response = ItemAtaResponse.model_validate(item)
    response.consumo = item.quantidade_total - item.saldo_disponivel
    return response


class ItemAtaService:
    def __init__(self, db: Session) -> None:
        self.repo = ItemAtaRepository(db)

    def list_filtered(
        self,
        page: int,
        size: int,
        descricao: str | None = None,
        fornecedor_id: int | None = None,
        preco_min: Decimal | None = None,
        preco_max: Decimal | None = None,
    ) -> PaginatedResponse[ItemAtaResponse]:
        result = self.repo.list_filtered(
            page=page,
            size=size,
            descricao=descricao,
            fornecedor_id=fornecedor_id,
            preco_min=preco_min,
            preco_max=preco_max,
        )
        return PaginatedResponse(
            items=[_to_item_response(i) for i in result.items],
            total=result.total,
            page=result.page,
            size=result.size,
            pages=result.pages,
        )

    def list_by_fornecedor(
        self, fornecedor_id: int, page: int, size: int
    ) -> PaginatedResponse[ItemAtaResponse]:
        result = self.repo.list_by_fornecedor(fornecedor_id, page, size)
        return PaginatedResponse(
            items=[_to_item_response(i) for i in result.items],
            total=result.total,
            page=result.page,
            size=result.size,
            pages=result.pages,
        )

    def get_by_id(self, item_id: int) -> ItemAtaResponse:
        item = self.repo.get_by_id(item_id)
        if item is None:
            raise NotFoundException("Item não encontrado")
        return _to_item_response(item)

    def create(self, data: ItemAtaCreate) -> ItemAtaResponse:
        item = self.repo.create(data)
        return _to_item_response(item)

    def update(self, item_id: int, data: ItemAtaUpdate) -> ItemAtaResponse:
        item = self.repo.get_by_id(item_id)
        if item is None:
            raise NotFoundException("Item não encontrado")
        updated = self.repo.update(item, data)
        return _to_item_response(updated)

    def delete(self, item_id: int) -> None:
        item = self.repo.get_by_id(item_id)
        if item is None:
            raise NotFoundException("Item não encontrado")
        self.repo.delete(item)
