from sqlalchemy import CheckConstraint, Integer, String
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column


class Base(DeclarativeBase):
    pass


class Existencia(Base):
    __tablename__ = "existencias"
    __table_args__ = (CheckConstraint("unidades >= 0"),)

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    sku: Mapped[str] = mapped_column(String(32), unique=True)
    unidades: Mapped[int] = mapped_column(Integer)
