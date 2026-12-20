from pydantic import BaseModel, ConfigDict, Field


class ExistenciaEntrada(BaseModel):
    sku: str = Field(min_length=2, max_length=32)
    unidades: int = Field(ge=0)


class ExistenciaSalida(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    sku: str
    unidades: int
    ubicacion: str | None = None
