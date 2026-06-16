from typing import Annotated

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.deps import get_current_user, require_roles
from app.core.exceptions import ForbiddenException
from app.db.session import get_db
from app.models.pedido import PedidoStatus
from app.models.user import User, UserRole
from app.schemas.common import PaginatedResponse
from app.schemas.pedido import PedidoCreate, PedidoResponse
from app.services.pedido_service import PedidoService

router = APIRouter(prefix="/pedidos", tags=["Pedidos"])


@router.post("", response_model=PedidoResponse, status_code=201)
def criar_pedido(
    data: PedidoCreate,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(require_roles(UserRole.BUYER))],
) -> PedidoResponse:
    return PedidoService(db).create(current_user, data)


@router.get("/meus", response_model=PaginatedResponse[PedidoResponse])
def meus_pedidos(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(require_roles(UserRole.BUYER))],
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
    status: PedidoStatus | None = None,
) -> PaginatedResponse[PedidoResponse]:
    return PedidoService(db).list_meus(current_user, page, size, status)


@router.get("/fornecedor", response_model=PaginatedResponse[PedidoResponse])
def pedidos_fornecedor(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(require_roles(UserRole.SUPPLIER))],
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
) -> PaginatedResponse[PedidoResponse]:
    if current_user.fornecedor_id is None:
        raise ForbiddenException("Fornecedor não vinculado ao usuário")
    return PedidoService(db).list_by_fornecedor(current_user.fornecedor_id, page, size)


@router.get("", response_model=PaginatedResponse[PedidoResponse])
def listar_pedidos(
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
    status: PedidoStatus | None = None,
) -> PaginatedResponse[PedidoResponse]:
    return PedidoService(db).list_all(page, size, status)


@router.get("/{pedido_id}", response_model=PedidoResponse)
def get_pedido(
    pedido_id: int,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> PedidoResponse:
    return PedidoService(db).get_by_id(pedido_id, current_user)


@router.patch("/{pedido_id}/aprovar", response_model=PedidoResponse)
def aprovar_pedido(
    pedido_id: int,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> PedidoResponse:
    return PedidoService(db).aprovar(pedido_id)


@router.patch("/{pedido_id}/rejeitar", response_model=PedidoResponse)
def rejeitar_pedido(
    pedido_id: int,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> PedidoResponse:
    return PedidoService(db).rejeitar(pedido_id)
