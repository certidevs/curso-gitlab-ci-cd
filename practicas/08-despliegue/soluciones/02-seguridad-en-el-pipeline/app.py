import os

DB_PASSWORD = os.environ.get("DB_PASSWORD", "")


def configuracion() -> dict[str, bool]:
    return {"tiene_clave": bool(DB_PASSWORD)}
