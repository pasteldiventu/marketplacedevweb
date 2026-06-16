from decimal import Decimal

from sqlalchemy import ForeignKey, Numeric, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.session import Base


class ItemAta(Base):
    __tablename__ = "itens_ata"

    id: Mapped[int] = mapped_column(primary_key=True)
    ata_id: Mapped[int] = mapped_column(ForeignKey("atas.id"), nullable=False, index=True)
    fornecedor_id: Mapped[int] = mapped_column(
        ForeignKey("fornecedores.id"), nullable=False, index=True
    )
    numero_item: Mapped[str] = mapped_column(String(20), nullable=False)
    descricao: Mapped[str] = mapped_column(Text, nullable=False)
    unidade_medida: Mapped[str] = mapped_column(String(20), nullable=False)
    marca_modelo: Mapped[str | None] = mapped_column(String(255), nullable=True)
    quantidade_total: Mapped[Decimal] = mapped_column(Numeric(15, 2), nullable=False)
    saldo_disponivel: Mapped[Decimal] = mapped_column(Numeric(15, 2), nullable=False)
    valor_unitario: Mapped[Decimal] = mapped_column(Numeric(15, 2), nullable=False)

    ata = relationship("Ata", back_populates="itens")
    fornecedor = relationship("Fornecedor", back_populates="itens")
    pedido_itens = relationship("PedidoItem", back_populates="item_ata")
