from collections.abc import AsyncIterator

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy import delete

from app.db import SessionLocal
from app.main import app
from app.models import Existencia


@pytest.fixture
async def client() -> AsyncIterator[AsyncClient]:
    async with SessionLocal() as session:
        await session.execute(delete(Existencia))
        await session.commit()

    async with AsyncClient(
        transport=ASGITransport(app=app),
        base_url="http://test",
    ) as cliente:
        yield cliente


@pytest.mark.asyncio
async def test_salud(client: AsyncClient) -> None:
    respuesta = await client.get("/salud")

    assert respuesta.status_code == 200
    assert respuesta.json() == {"estado": "ok"}


@pytest.mark.asyncio
async def test_crea_y_consulta_existencia(client: AsyncClient) -> None:
    creada = await client.post(
        "/existencias",
        json={"sku": "brujula-azul", "unidades": 7},
    )
    respuesta = await client.get("/existencias")

    assert creada.status_code == 201
    assert creada.json()["sku"] == "brujula-azul"
    assert respuesta.json()[0]["unidades"] == 7


@pytest.mark.asyncio
async def test_lista_vacia(client: AsyncClient) -> None:
    respuesta = await client.get("/existencias")

    assert respuesta.status_code == 200
    assert respuesta.json() == []


@pytest.mark.asyncio
async def test_rechaza_unidades_negativas(client: AsyncClient) -> None:
    respuesta = await client.post(
        "/existencias",
        json={"sku": "brujula-roja", "unidades": -1},
    )

    assert respuesta.status_code == 422
