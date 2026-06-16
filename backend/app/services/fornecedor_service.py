from sqlalchemy.orm import Session

from app.core.exceptions import NotFoundException
from app.repositories.fornecedor_repository import FornecedorRepository
from app.schemas.common import PaginatedResponse
from app.schemas.fornecedor import FornecedorCreate, FornecedorResponse, FornecedorUpdate


class FornecedorService:
    def __init__(self, db: Session) -> None:
        self.repo = FornecedorRepository(db)

    def list_all(
        self, page: int, size: int, search: str | None = None
    ) -> PaginatedResponse[FornecedorResponse]:
        result = self.repo.list_all(page, size, search)
        return PaginatedResponse(
            items=[FornecedorResponse.model_validate(i) for i in result.items],
            total=result.total,
            page=result.page,
            size=result.size,
            pages=result.pages,
        )

    def get_by_id(self, fornecedor_id: int) -> FornecedorResponse:
        fornecedor = self.repo.get_by_id(fornecedor_id)
        if fornecedor is None:
            raise NotFoundException("Fornecedor não encontrado")
        return FornecedorResponse.model_validate(fornecedor)

    def create(self, data: FornecedorCreate) -> FornecedorResponse:
        fornecedor = self.repo.create(data)
        return FornecedorResponse.model_validate(fornecedor)

    def update(self, fornecedor_id: int, data: FornecedorUpdate) -> FornecedorResponse:
        fornecedor = self.repo.get_by_id(fornecedor_id)
        if fornecedor is None:
            raise NotFoundException("Fornecedor não encontrado")
        updated = self.repo.update(fornecedor, data)
        return FornecedorResponse.model_validate(updated)

    def delete(self, fornecedor_id: int) -> None:
        fornecedor = self.repo.get_by_id(fornecedor_id)
        if fornecedor is None:
            raise NotFoundException("Fornecedor não encontrado")
        self.repo.delete(fornecedor)
