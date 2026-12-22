import psycopg
import pytest

from catalogo import existencias


def test_rechaza_unidades_negativas():
    with existencias.conectar() as conexion:
        with pytest.raises(psycopg.errors.CheckViolation):
            existencias.guardar(conexion, "BOT-020", -1)
