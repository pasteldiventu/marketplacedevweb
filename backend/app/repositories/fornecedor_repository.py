from sqlalchemy import or_, select
from sqlalchemy.orm import Session

from app.models.fornecedor import Fornecedor
from app.repositories.base import PageResult, paginate
from app.schemas.fornecedor import FornecedorCreate, FornecedorUpdate


class FornecedorRepository:
    def __init__(self, db: Session) -> None:
        self.db = db

    def get_by_id(self, fornecedor_id: int) -> Fornecedor | None:
        return self.db.get(Fornecedor, fornecedor_id)

    def list_all(
        self, page: int, size: int, search: str | None = None
    ) -> PageResult[Fornecedor]:
        stmt = select(Fornecedor).order_by(Fornecedor.razao_social)
        if search:
            pattern = f"%{search}%"
            stmt = stmt.where(
                or_(Fornecedor.razao_social.ilike(pattern), Fornecedor.cnpj.ilike(pattern))
            )
        return paginate(self.db, stmt, page, size)

    def create(self, data: FornecedorCreate) -> Fornecedor:
        fornecedor = Fornecedor(**data.model_dump())
        self.db.add(fornecedor)
        self.db.commit()
        self.db.refresh(fornecedor)
        return fornecedor

    def update(self, fornecedor: Fornecedor, data: FornecedorUpdate) -> Fornecedor:
        for key, value in data.model_dump(exclude_unset=True).items():
            setattr(fornecedor, key, value)
        self.db.commit()
        self.db.refresh(fornecedor)
        return fornecedor

    def delete(self, fornecedor: Fornecedor) -> None:
        self.db.delete(fornecedor)
        self.db.commit()
