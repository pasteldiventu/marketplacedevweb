from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.ata import Ata
from app.repositories.base import PageResult, paginate
from app.schemas.ata import AtaCreate, AtaUpdate


class AtaRepository:
    def __init__(self, db: Session) -> None:
        self.db = db

    def get_by_id(self, ata_id: int) -> Ata | None:
        return self.db.get(Ata, ata_id)

    def list_all(self, page: int, size: int) -> PageResult[Ata]:
        stmt = select(Ata).order_by(Ata.numero_ata)
        return paginate(self.db, stmt, page, size)

    def create(self, data: AtaCreate) -> Ata:
        ata = Ata(**data.model_dump())
        self.db.add(ata)
        self.db.commit()
        self.db.refresh(ata)
        return ata

    def update(self, ata: Ata, data: AtaUpdate) -> Ata:
        for key, value in data.model_dump(exclude_unset=True).items():
            setattr(ata, key, value)
        self.db.commit()
        self.db.refresh(ata)
        return ata

    def delete(self, ata: Ata) -> None:
        self.db.delete(ata)
        self.db.commit()
