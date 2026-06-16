from decimal import Decimal

from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.models.item_ata import ItemAta
from app.models.pedido import Pedido, PedidoItem, PedidoStatus
from app.repositories.base import PageResult, paginate
from app.schemas.pedido import PedidoCreate


class PedidoRepository:
    def __init__(self, db: Session) -> None:
        self.db = db

    def _load_options(self):
        return (
            joinedload(Pedido.itens).joinedload(PedidoItem.item_ata).joinedload(ItemAta.fornecedor),
            joinedload(Pedido.itens).joinedload(PedidoItem.item_ata).joinedload(ItemAta.ata),
        )

    def get_by_id(self, pedido_id: int) -> Pedido | None:
        stmt = select(Pedido).options(*self._load_options()).where(Pedido.id == pedido_id)
        return self.db.scalar(stmt)

    def list_by_user(
        self, user_id: int, page: int, size: int, status: PedidoStatus | None = None
    ) -> PageResult[Pedido]:
        stmt = (
            select(Pedido)
            .options(joinedload(Pedido.itens).joinedload(PedidoItem.item_ata).joinedload(ItemAta.fornecedor))
            .where(Pedido.user_id == user_id)
            .order_by(Pedido.created_at.desc())
        )
        if status:
            stmt = stmt.where(Pedido.status == status)
        return paginate(self.db, stmt, page, size)

    def list_all(
        self, page: int, size: int, status: PedidoStatus | None = None
    ) -> PageResult[Pedido]:
        stmt = (
            select(Pedido)
            .options(joinedload(Pedido.itens).joinedload(PedidoItem.item_ata).joinedload(ItemAta.fornecedor))
            .order_by(Pedido.created_at.desc())
        )
        if status:
            stmt = stmt.where(Pedido.status == status)
        return paginate(self.db, stmt, page, size)

    def list_by_fornecedor(
        self, fornecedor_id: int, page: int, size: int
    ) -> PageResult[Pedido]:
        stmt = (
            select(Pedido)
            .join(Pedido.itens)
            .join(PedidoItem.item_ata)
            .options(joinedload(Pedido.itens).joinedload(PedidoItem.item_ata).joinedload(ItemAta.fornecedor))
            .where(ItemAta.fornecedor_id == fornecedor_id)
            .order_by(Pedido.created_at.desc())
            .distinct()
        )
        return paginate(self.db, stmt, page, size)

    def create(self, user_id: int, data: PedidoCreate, valor_total: Decimal) -> Pedido:
        pedido = Pedido(user_id=user_id, valor_total=valor_total, status=PedidoStatus.PENDENTE)
        self.db.add(pedido)
        self.db.flush()

        for item_data in data.itens:
            item_ata = self.db.get(ItemAta, item_data.item_ata_id)
            if item_ata is None:
                raise ValueError(f"Item {item_data.item_ata_id} não encontrado")
            pedido_item = PedidoItem(
                pedido_id=pedido.id,
                item_ata_id=item_data.item_ata_id,
                quantidade=item_data.quantidade,
                valor_unitario=item_ata.valor_unitario,
            )
            self.db.add(pedido_item)

        self.db.commit()
        result = self.get_by_id(pedido.id)
        assert result is not None
        return result

    def update_status(self, pedido: Pedido, status: PedidoStatus) -> Pedido:
        pedido.status = status
        self.db.commit()
        result = self.get_by_id(pedido.id)
        assert result is not None
        return result
