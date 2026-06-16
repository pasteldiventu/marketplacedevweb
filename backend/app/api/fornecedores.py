from typing import Annotated

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.deps import get_current_user, require_roles
from app.db.session import get_db
from app.models.user import User, UserRole
from app.schemas.common import PaginatedResponse
from app.schemas.fornecedor import FornecedorCreate, FornecedorResponse, FornecedorUpdate
from app.services.fornecedor_service import FornecedorService

router = APIRouter(prefix="/fornecedores", tags=["Fornecedores"])


@router.get("", response_model=PaginatedResponse[FornecedorResponse])
def list_fornecedores(
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
    search: str | None = None,
) -> PaginatedResponse[FornecedorResponse]:
    return FornecedorService(db).list_all(page, size, search)


@router.get("/{fornecedor_id}", response_model=FornecedorResponse)
def get_fornecedor(
    fornecedor_id: int,
    db: Annotated[Session, Depends(get_db)],
    current_user: Annotated[User, Depends(get_current_user)],
) -> FornecedorResponse:
    if current_user.role == UserRole.SUPPLIER and current_user.fornecedor_id != fornecedor_id:
        from app.core.exceptions import ForbiddenException
        raise ForbiddenException()
    if current_user.role not in (UserRole.ADMIN, UserRole.SUPPLIER):
        from app.core.exceptions import ForbiddenException
        raise ForbiddenException()
    return FornecedorService(db).get_by_id(fornecedor_id)


@router.post("", response_model=FornecedorResponse, status_code=201)
def create_fornecedor(
    data: FornecedorCreate,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> FornecedorResponse:
    return FornecedorService(db).create(data)


@router.put("/{fornecedor_id}", response_model=FornecedorResponse)
def update_fornecedor(
    fornecedor_id: int,
    data: FornecedorUpdate,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> FornecedorResponse:
    return FornecedorService(db).update(fornecedor_id, data)


@router.delete("/{fornecedor_id}", status_code=204)
def delete_fornecedor(
    fornecedor_id: int,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> None:
    FornecedorService(db).delete(fornecedor_id)
