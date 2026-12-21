import sqlite3

CONSULTA = "SELECT referencia, nombre FROM productos WHERE nombre LIKE ?"


def buscar(conexion: sqlite3.Connection, nombre: str) -> list[tuple]:
    return conexion.execute(CONSULTA, (f"%{nombre}%",)).fetchall()
