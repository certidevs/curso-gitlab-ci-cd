from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, status
from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.db import get_session
from app.models import Existencia
from app.schemas import ExistenciaEntrada, ExistenciaSalida

SessionDep = Annotated[AsyncSession, Depends(get_session)]
app = FastAPI(title="Brújula, existencias", version="1.0.0")


@app.get("/salud")
async def salud() -> dict[str, str]:
    return {"estado": "ok"}


@app.get("/existencias", response_model=list[ExistenciaSalida])
async def listar_existencias(session: SessionDep) -> list[Existencia]:
    resultado = await session.execute(select(Existencia).order_by(Existencia.sku))
    return list(resultado.scalars().all())


@app.post(
    "/existencias",
    response_model=ExistenciaSalida,
    status_code=status.HTTP_201_CREATED,
)
async def crear_existencia(
    datos: ExistenciaEntrada,
    session: SessionDep,
) -> Existencia:
    existencia = Existencia(**datos.model_dump())
    session.add(existencia)
    try:
        await session.commit()
    except IntegrityError as error:
        await session.rollback()
        raise HTTPException(status_code=409, detail="El SKU ya existe") from error
    await session.refresh(existencia)
    return existencia
