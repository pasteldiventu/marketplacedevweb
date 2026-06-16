from typing import Annotated

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.deps import require_roles
from app.db.session import get_db
from app.models.user import User, UserRole
from app.schemas.ata import AtaCreate, AtaResponse, AtaUpdate
from app.schemas.common import PaginatedResponse
from app.services.ata_service import AtaService

router = APIRouter(prefix="/atas", tags=["Atas"])


@router.get("", response_model=PaginatedResponse[AtaResponse])
def list_atas(
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
    page: int = Query(1, ge=1),
    size: int = Query(20, ge=1, le=100),
) -> PaginatedResponse[AtaResponse]:
    return AtaService(db).list_all(page, size)


@router.get("/{ata_id}", response_model=AtaResponse)
def get_ata(
    ata_id: int,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> AtaResponse:
    return AtaService(db).get_by_id(ata_id)


@router.post("", response_model=AtaResponse, status_code=201)
def create_ata(
    data: AtaCreate,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> AtaResponse:
    return AtaService(db).create(data)


@router.put("/{ata_id}", response_model=AtaResponse)
def update_ata(
    ata_id: int,
    data: AtaUpdate,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> AtaResponse:
    return AtaService(db).update(ata_id, data)


@router.delete("/{ata_id}", status_code=204)
def delete_ata(
    ata_id: int,
    db: Annotated[Session, Depends(get_db)],
    _: Annotated[User, Depends(require_roles(UserRole.ADMIN))],
) -> None:
    AtaService(db).delete(ata_id)
