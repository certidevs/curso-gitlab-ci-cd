import sqlite3


def buscar(conexion: sqlite3.Connection, nombre: str) -> list[tuple]:
    consulta = f"SELECT referencia, nombre FROM productos WHERE nombre LIKE '%{nombre}%'"
    return conexion.execute(consulta).fetchall()
