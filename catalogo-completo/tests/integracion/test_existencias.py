import os

import pytest

from catalogo import existencias

pytestmark = pytest.mark.skipif("DATABASE_URL" not in os.environ, reason="sin base de datos")


def test_guarda_y_actualiza_unidades():
    with existencias.conectar() as conexion:
        existencias.guardar(conexion, "BOT-010", 12)
        existencias.guardar(conexion, "BOT-010", 9)
        assert existencias.consultar(conexion, "BOT-010") == 9


def test_referencia_desconocida():
    with existencias.conectar() as conexion:
        existencias.guardar(conexion, "FRO-004", 3)
        assert existencias.consultar(conexion, "NO-EXISTE") == 0
