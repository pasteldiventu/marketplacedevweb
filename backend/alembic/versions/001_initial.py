"""initial migration

Revision ID: 001
Revises:
Create Date: 2024-01-01 00:00:00.000000
"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op

revision: str = "001"
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "fornecedores",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("cnpj", sa.String(length=18), nullable=False),
        sa.Column("razao_social", sa.String(length=255), nullable=False),
        sa.Column("telefone", sa.String(length=20), nullable=True),
        sa.Column("email", sa.String(length=255), nullable=True),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index(op.f("ix_fornecedores_cnpj"), "fornecedores", ["cnpj"], unique=True)

    op.create_table(
        "atas",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("numero_ata", sa.String(length=50), nullable=False),
        sa.Column("processo_administrativo", sa.String(length=100), nullable=False),
        sa.Column("orgao_gerenciador", sa.String(length=255), nullable=False),
        sa.Column("data_publicacao", sa.Date(), nullable=False),
        sa.Column("vigencia_meses", sa.Integer(), nullable=False),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index(op.f("ix_atas_numero_ata"), "atas", ["numero_ata"], unique=True)

    op.create_table(
        "users",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("name", sa.String(length=255), nullable=False),
        sa.Column("email", sa.String(length=255), nullable=False),
        sa.Column("password_hash", sa.String(length=255), nullable=False),
        sa.Column(
            "role",
            sa.Enum("ADMIN", "BUYER", "SUPPLIER", name="userrole"),
            nullable=False,
        ),
        sa.Column("fornecedor_id", sa.Integer(), nullable=True),
        sa.ForeignKeyConstraint(["fornecedor_id"], ["fornecedores.id"]),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index(op.f("ix_users_email"), "users", ["email"], unique=True)

    op.create_table(
        "itens_ata",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("ata_id", sa.Integer(), nullable=False),
        sa.Column("fornecedor_id", sa.Integer(), nullable=False),
        sa.Column("numero_item", sa.String(length=20), nullable=False),
        sa.Column("descricao", sa.Text(), nullable=False),
        sa.Column("unidade_medida", sa.String(length=20), nullable=False),
        sa.Column("marca_modelo", sa.String(length=255), nullable=True),
        sa.Column("quantidade_total", sa.Numeric(precision=15, scale=2), nullable=False),
        sa.Column("saldo_disponivel", sa.Numeric(precision=15, scale=2), nullable=False),
        sa.Column("valor_unitario", sa.Numeric(precision=15, scale=2), nullable=False),
        sa.ForeignKeyConstraint(["ata_id"], ["atas.id"]),
        sa.ForeignKeyConstraint(["fornecedor_id"], ["fornecedores.id"]),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index(op.f("ix_itens_ata_ata_id"), "itens_ata", ["ata_id"], unique=False)
    op.create_index(
        op.f("ix_itens_ata_fornecedor_id"), "itens_ata", ["fornecedor_id"], unique=False
    )

    op.create_table(
        "pedidos",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("user_id", sa.Integer(), nullable=False),
        sa.Column(
            "status",
            sa.Enum("PENDENTE", "APROVADO", "REJEITADO", name="pedidostatus"),
            nullable=False,
        ),
        sa.Column("valor_total", sa.Numeric(precision=15, scale=2), nullable=False),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(["user_id"], ["users.id"]),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index(op.f("ix_pedidos_status"), "pedidos", ["status"], unique=False)
    op.create_index(op.f("ix_pedidos_user_id"), "pedidos", ["user_id"], unique=False)

    op.create_table(
        "pedido_itens",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("pedido_id", sa.Integer(), nullable=False),
        sa.Column("item_ata_id", sa.Integer(), nullable=False),
        sa.Column("quantidade", sa.Numeric(precision=15, scale=2), nullable=False),
        sa.Column("valor_unitario", sa.Numeric(precision=15, scale=2), nullable=False),
        sa.ForeignKeyConstraint(["item_ata_id"], ["itens_ata.id"]),
        sa.ForeignKeyConstraint(["pedido_id"], ["pedidos.id"]),
        sa.PrimaryKeyConstraint("id"),
    )
    op.create_index(
        op.f("ix_pedido_itens_item_ata_id"), "pedido_itens", ["item_ata_id"], unique=False
    )
    op.create_index(
        op.f("ix_pedido_itens_pedido_id"), "pedido_itens", ["pedido_id"], unique=False
    )


def downgrade() -> None:
    op.drop_table("pedido_itens")
    op.drop_table("pedidos")
    op.drop_table("itens_ata")
    op.drop_table("users")
    op.drop_table("atas")
    op.drop_table("fornecedores")
    op.execute("DROP TYPE IF EXISTS pedidostatus")
    op.execute("DROP TYPE IF EXISTS userrole")
