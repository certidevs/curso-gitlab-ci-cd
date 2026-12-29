DB_PASSWORD = "clave-escrita-a-fuego"


def configuracion() -> dict[str, bool]:
    return {"tiene_clave": bool(DB_PASSWORD)}
