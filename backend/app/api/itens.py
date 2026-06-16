from decimal import Decimal
from typing import Annotated

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.deps import get_current_user, require_roles
from app.core.exceptions import ForbiddenException
from app.db.session import get_db
from app.models.user import User, UserRole
from app.schemas.common import PaginatedResponse
from app.schemas.item_ata import ItemAtaCreate, ItemAtaResponse, ItemAtaUpdate
from app.services.item_ata_service import ItemAtaService

router = APIRouter(prefix="/itens", tags=["Itens"])


@router.get("", response_model=PaginatedResponse[ItemAtaResponse])
def list_itens(
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(get_current_user)],
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
    descricao: str | None = None,
    fornecedor_id: int | None = None,
    preco_min: Decimal | None = Query(None, ge=0),
    preco_max: Decimal | None = Query(None, ge=0),
) -> PaginatedResponse[ItemAtaResponse]:
    return ItemAtaService(db).list_filtered(
        page=page,
        size=size,
        descricao=descricao,
        fornecedor_id=fornecedor_id,
        preco_min=preco_min,
        preco_max=preco_max,
    )


@router.get("/meus", response_model=PaginatedResponse[ItemAtaResponse])
def list_meus_itens(
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(require_roles(UserRole.SUPPLIER))],
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
) -> PaginatedResponse[ItemAtaResponse]:
    if current_user.fornecedor_id is None:
        raise ForbiddenException("Fornecedor não vinculado ao usuário")
    return ItemAtaService(db).list_by_fornecedor(current_user.fornecedor_id, page, size)


@router.get("/{item_id}", response_model=ItemAtaResponse)
def get_item(
    item_id: int,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(get_current_user)],
) -> ItemAtaResponse:
    return ItemAtaService(db).get_by_id(item_id)


@router.post("", response_model=ItemAtaResponse, status_code=201)
def create_item(
    data: ItemAtaCreate,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> ItemAtaResponse:
    return ItemAtaService(db).create(data)


@router.put("/{item_id}", response_model=ItemAtaResponse)
def update_item(
    item_id: int,
    data: ItemAtaUpdate,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> ItemAtaResponse:
    return ItemAtaService(db).update(item_id, data)


@router.delete("/{item_id}", status_code=204)
def delete_item(
    item_id: int,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> None:
    ItemAtaService(db).delete(item_id)
