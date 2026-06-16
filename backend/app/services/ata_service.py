from sqlalchemy.orm import Session

from app.core.exceptions import NotFoundException
from app.repositories.ata_repository import AtaRepository
from app.schemas.ata import AtaCreate, AtaResponse, AtaUpdate
from app.schemas.common import PaginatedResponse


class AtaService:
    def __init__(self, db: Session) -> None:
        self.repo = AtaRepository(db)

    def list_all(self, page: int, size: int) -> PaginatedResponse[AtaResponse]:
        result = self.repo.list_all(page, size)
        return PaginatedResponse(
            items=[AtaResponse.model_validate(i) for i in result.items],
            total=result.total,
            page=result.page,
            size=result.size,
            pages=result.pages,
        )

    def get_by_id(self, ata_id: int) -> AtaResponse:
        ata = self.repo.get_by_id(ata_id)
        if ata is None:
            raise NotFoundException("Ata não encontrada")
        return AtaResponse.model_validate(ata)

    def create(self, data: AtaCreate) -> AtaResponse:
        ata = self.repo.create(data)
        return AtaResponse.model_validate(ata)

    def update(self, ata_id: int, data: AtaUpdate) -> AtaResponse:
        ata = self.repo.get_by_id(ata_id)
        if ata is None:
            raise NotFoundException("Ata não encontrada")
        updated = self.repo.update(ata, data)
        return AtaResponse.model_validate(updated)

    def delete(self, ata_id: int) -> None:
        ata = self.repo.get_by_id(ata_id)
        if ata is None:
            raise NotFoundException("Ata não encontrada")
        self.repo.delete(ata)
