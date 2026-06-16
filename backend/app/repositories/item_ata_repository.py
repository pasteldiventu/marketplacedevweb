from decimal import Decimal

from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.models.item_ata import ItemAta
from app.repositories.base import PageResult, paginate
from app.schemas.item_ata import ItemAtaCreate, ItemAtaUpdate


class ItemAtaRepository:
    def __init__(self, db: Session) -> None:
        self.db = db

    def get_by_id(self, item_id: int) -> ItemAta | None:
        stmt = (
            select(ItemAta)
            .options(joinedload(ItemAta.fornecedor), joinedload(ItemAta.ata))
            .where(ItemAta.id == item_id)
        )
        return self.db.scalar(stmt)

    def list_filtered(
        self,
        page: int,
        size: int,
        descricao: str | None = None,
        fornecedor_id: int | None = None,
        preco_min: Decimal | None = None,
        preco_max: Decimal | None = None,
        fornecedor_ids: list[int] | None = None,
    ) -> PageResult[ItemAta]:
        stmt = (
            select(ItemAta)
            .options(joinedload(ItemAta.fornecedor), joinedload(ItemAta.ata))
            .order_by(ItemAta.descricao)
        )
        if descricao:
            stmt = stmt.where(ItemAta.descricao.ilike(f"%{descricao}%"))
        if fornecedor_id:
            stmt = stmt.where(ItemAta.fornecedor_id == fornecedor_id)
        if fornecedor_ids is not None:
            stmt = stmt.where(ItemAta.fornecedor_id.in_(fornecedor_ids))
        if preco_min is not None:
            stmt = stmt.where(ItemAta.valor_unitario >= preco_min)
        if preco_max is not None:
            stmt = stmt.where(ItemAta.valor_unitario <= preco_max)
        return paginate(self.db, stmt, page, size)

    def list_by_fornecedor(self, fornecedor_id: int, page: int, size: int) -> PageResult[ItemAta]:
        return self.list_filtered(page=page, size=size, fornecedor_id=fornecedor_id)

    def create(self, data: ItemAtaCreate) -> ItemAta:
        item = ItemAta(
            **data.model_dump(),
            saldo_disponivel=data.quantidade_total,
        )
        self.db.add(item)
        self.db.commit()
        self.db.refresh(item)
        return self.get_by_id(item.id)  # type: ignore[return-value]

    def update(self, item: ItemAta, data: ItemAtaUpdate) -> ItemAta:
        for key, value in data.model_dump(exclude_unset=True).items():
            setattr(item, key, value)
        self.db.commit()
        self.db.refresh(item)
        return self.get_by_id(item.id)  # type: ignore[return-value]

    def delete(self, item: ItemAta) -> None:
        self.db.delete(item)
        self.db.commit()
