"""Seed database with demo data."""

from datetime import date
from decimal import Decimal

import app.db.base  # noqa: F401
from sqlalchemy import select

from app.core.security import get_password_hash
from app.db.session import SessionLocal
from app.models.ata import Ata
from app.models.fornecedor import Fornecedor
from app.models.item_ata import ItemAta
from app.models.user import User, UserRole


def seed() -> None:
    db = SessionLocal()
    try:
        if db.scalar(select(User).limit(1)):
            print("Seed já executado, pulando...")
            return

        fornecedor = Fornecedor(
            cnpj="12.345.678/0001-90",
            razao_social="TechSupply Ltda",
            telefone="(11) 99999-0000",
            email="contato@techsupply.com",
        )
        db.add(fornecedor)
        db.flush()

        ata = Ata(
            numero_ata="ARP-2024/001",
            processo_administrativo="PA-12345/2024",
            orgao_gerenciador="Secretaria de Administração",
            data_publicacao=date(2024, 1, 15),
            vigencia_meses=12,
        )
        db.add(ata)
        db.flush()

        itens = [
            ItemAta(
                ata_id=ata.id,
                fornecedor_id=fornecedor.id,
                numero_item="001",
                descricao="Notebook Dell Inspiron 15 - i5 8GB 256GB SSD",
                unidade_medida="UN",
                marca_modelo="Dell Inspiron 15",
                quantidade_total=Decimal("100"),
                saldo_disponivel=Decimal("100"),
                valor_unitario=Decimal("3500.00"),
            ),
            ItemAta(
                ata_id=ata.id,
                fornecedor_id=fornecedor.id,
                numero_item="002",
                descricao="Monitor LED 24 polegadas Full HD",
                unidade_medida="UN",
                marca_modelo="LG 24MK430",
                quantidade_total=Decimal("200"),
                saldo_disponivel=Decimal("200"),
                valor_unitario=Decimal("850.00"),
            ),
            ItemAta(
                ata_id=ata.id,
                fornecedor_id=fornecedor.id,
                numero_item="003",
                descricao="Mouse óptico USB com fio",
                unidade_medida="UN",
                marca_modelo="Logitech M90",
                quantidade_total=Decimal("500"),
                saldo_disponivel=Decimal("500"),
                valor_unitario=Decimal("25.00"),
            ),
            ItemAta(
                ata_id=ata.id,
                fornecedor_id=fornecedor.id,
                numero_item="004",
                descricao="Teclado ABNT2 USB",
                unidade_medida="UN",
                marca_modelo="Multilaser TC193",
                quantidade_total=Decimal("300"),
                saldo_disponivel=Decimal("300"),
                valor_unitario=Decimal("45.00"),
            ),
            ItemAta(
                ata_id=ata.id,
                fornecedor_id=fornecedor.id,
                numero_item="005",
                descricao="Impressora multifuncional laser A4",
                unidade_medida="UN",
                marca_modelo="HP LaserJet Pro MFP",
                quantidade_total=Decimal("50"),
                saldo_disponivel=Decimal("50"),
                valor_unitario=Decimal("2200.00"),
            ),
        ]
        db.add_all(itens)

        users = [
            User(
                name="Administrador",
                email="admin@teste.com",
                password_hash=get_password_hash("123456"),
                role=UserRole.ADMIN,
            ),
            User(
                name="Comprador",
                email="comprador@teste.com",
                password_hash=get_password_hash("123456"),
                role=UserRole.BUYER,
            ),
            User(
                name="Fornecedor",
                email="fornecedor@teste.com",
                password_hash=get_password_hash("123456"),
                role=UserRole.SUPPLIER,
                fornecedor_id=fornecedor.id,
            ),
        ]
        db.add_all(users)
        db.commit()
        print("Seed executado com sucesso!")
    finally:
        db.close()


if __name__ == "__main__":
    seed()
