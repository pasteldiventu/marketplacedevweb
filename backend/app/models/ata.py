from datetime import date

from sqlalchemy import Date, Integer, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.session import Base


class Ata(Base):
    __tablename__ = "atas"

    id: Mapped[int] = mapped_column(primary_key=True)
    numero_ata: Mapped[str] = mapped_column(String(50), unique=True, nullable=False, index=True)
    processo_administrativo: Mapped[str] = mapped_column(String(100), nullable=False)
    orgao_gerenciador: Mapped[str] = mapped_column(String(255), nullable=False)
    data_publicacao: Mapped[date] = mapped_column(Date, nullable=False)
    vigencia_meses: Mapped[int] = mapped_column(Integer, nullable=False)

    itens = relationship("ItemAta", back_populates="ata")
