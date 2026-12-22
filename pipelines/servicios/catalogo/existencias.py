import os

import psycopg

TABLA = """
CREATE TABLE IF NOT EXISTS existencias (
    referencia text PRIMARY KEY,
    unidades integer NOT NULL CHECK (unidades >= 0)
)
"""

GUARDAR = """
INSERT INTO existencias VALUES (%s, %s)
ON CONFLICT (referencia) DO UPDATE SET unidades = excluded.unidades
"""


def conectar() -> psycopg.Connection:
    return psycopg.connect(os.environ["DATABASE_URL"], autocommit=True)


def guardar(conexion: psycopg.Connection, referencia: str, unidades: int) -> None:
    conexion.execute(TABLA)
    conexion.execute(GUARDAR, (referencia, unidades))


def consultar(conexion: psycopg.Connection, referencia: str) -> int:
    consulta = "SELECT unidades FROM existencias WHERE referencia = %s"
    fila = conexion.execute(consulta, (referencia,)).fetchone()
    return fila[0] if fila else 0
