from decimal import Decimal

from sqlalchemy.orm import Session

from app.core.exceptions import AppException, ForbiddenException, NotFoundException
from app.models.item_ata import ItemAta
from app.models.pedido import PedidoStatus
from app.models.user import User, UserRole
from app.repositories.item_ata_repository import ItemAtaRepository
from app.repositories.pedido_repository import PedidoRepository
from app.schemas.common import PaginatedResponse
from app.schemas.pedido import PedidoCreate, PedidoResponse


class PedidoService:
    def __init__(self, db: Session) -> None:
        self.db = db
        self.pedido_repo = PedidoRepository(db)
        self.item_repo = ItemAtaRepository(db)

    def _to_response(self, pedido) -> PedidoResponse:
        return PedidoResponse.model_validate(pedido)

    def _validate_saldo(self, data: PedidoCreate) -> Decimal:
        valor_total = Decimal("0")
        for item_data in data.itens:
            item = self.db.get(ItemAta, item_data.item_ata_id)
            if item is None:
                raise NotFoundException(f"Item {item_data.item_ata_id} não encontrado")
            if item_data.quantidade > item.saldo_disponivel:
                raise AppException(
                    f"Quantidade solicitada ({item_data.quantidade}) excede o saldo "
                    f"disponível ({item.saldo_disponivel}) do item '{item.descricao}'"
                )
            valor_total += item_data.quantidade * item.valor_unitario
        return valor_total

    def create(self, user: User, data: PedidoCreate) -> PedidoResponse:
        if user.role != UserRole.BUYER:
            raise ForbiddenException("Apenas compradores podem criar pedidos")
        valor_total = self._validate_saldo(data)
        pedido = self.pedido_repo.create(user.id, data, valor_total)
        return self._to_response(pedido)

    def list_meus(
        self, user: User, page: int, size: int, status: PedidoStatus | None = None
    ) -> PaginatedResponse[PedidoResponse]:
        result = self.pedido_repo.list_by_user(user.id, page, size, status)
        return PaginatedResponse(
            items=[self._to_response(p) for p in result.items],
            total=result.total,
            page=result.page,
            size=result.size,
            pages=result.pages,
        )

    def list_all(
        self, page: int, size: int, status: PedidoStatus | None = None
    ) -> PaginatedResponse[PedidoResponse]:
        result = self.pedido_repo.list_all(page, size, status)
        return PaginatedResponse(
            items=[self._to_response(p) for p in result.items],
            total=result.total,
            page=result.page,
            size=result.size,
            pages=result.pages,
        )

    def list_by_fornecedor(
        self, fornecedor_id: int, page: int, size: int
    ) -> PaginatedResponse[PedidoResponse]:
        result = self.pedido_repo.list_by_fornecedor(fornecedor_id, page, size)
        return PaginatedResponse(
            items=[self._to_response(p) for p in result.items],
            total=result.total,
            page=result.page,
            size=result.size,
            pages=result.pages,
        )

    def get_by_id(self, pedido_id: int, user: User) -> PedidoResponse:
        pedido = self.pedido_repo.get_by_id(pedido_id)
        if pedido is None:
            raise NotFoundException("Pedido não encontrado")

        if user.role == UserRole.BUYER and pedido.user_id != user.id:
            raise ForbiddenException("Você não tem acesso a este pedido")

        if user.role == UserRole.SUPPLIER:
            fornecedor_id = user.fornecedor_id
            if fornecedor_id is None:
                raise ForbiddenException("Fornecedor não vinculado ao usuário")
            has_item = any(
                pi.item_ata.fornecedor_id == fornecedor_id for pi in pedido.itens
            )
            if not has_item:
                raise ForbiddenException("Você não tem acesso a este pedido")

        return self._to_response(pedido)

    def aprovar(self, pedido_id: int) -> PedidoResponse:
        pedido = self.pedido_repo.get_by_id(pedido_id)
        if pedido is None:
            raise NotFoundException("Pedido não encontrado")

        if pedido.status == PedidoStatus.APROVADO:
            raise AppException("Pedido já está aprovado")
        if pedido.status == PedidoStatus.REJEITADO:
            raise AppException("Não é possível aprovar um pedido rejeitado")

        for pedido_item in pedido.itens:
            item = self.db.get(ItemAta, pedido_item.item_ata_id)
            if item is None:
                raise NotFoundException(f"Item {pedido_item.item_ata_id} não encontrado")
            if pedido_item.quantidade > item.saldo_disponivel:
                raise AppException(
                    f"Saldo insuficiente para o item '{item.descricao}'. "
                    f"Disponível: {item.saldo_disponivel}, Solicitado: {pedido_item.quantidade}"
                )
            item.saldo_disponivel -= pedido_item.quantidade

        updated = self.pedido_repo.update_status(pedido, PedidoStatus.APROVADO)
        return self._to_response(updated)

    def rejeitar(self, pedido_id: int) -> PedidoResponse:
        pedido = self.pedido_repo.get_by_id(pedido_id)
        if pedido is None:
            raise NotFoundException("Pedido não encontrado")

        if pedido.status == PedidoStatus.APROVADO:
            raise AppException("Não é possível rejeitar um pedido já aprovado")
        if pedido.status == PedidoStatus.REJEITADO:
            raise AppException("Pedido já está rejeitado")

        updated = self.pedido_repo.update_status(pedido, PedidoStatus.REJEITADO)
        return self._to_response(updated)
