"""Crea la tabla de existencias."""

import sqlalchemy as sa
from alembic import op

revision = "0001_existencias"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "existencias",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("sku", sa.String(length=32), nullable=False),
        sa.Column("unidades", sa.Integer(), nullable=False),
        sa.CheckConstraint("unidades >= 0"),
        sa.PrimaryKeyConstraint("id"),
        sa.UniqueConstraint("sku"),
    )


def downgrade() -> None:
    op.drop_table("existencias")
